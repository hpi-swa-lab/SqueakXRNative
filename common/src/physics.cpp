#include <Jolt/Jolt.h>

#include <Jolt/Core/Factory.h>
#include <Jolt/Core/JobSystemSingleThreaded.h>
#include <Jolt/Core/TempAllocator.h>
#include <Jolt/Physics/Collision/GroupFilterTable.h>
#include <Jolt/Physics/Body/BodyCreationSettings.h>
#include <Jolt/Physics/Body/BodyLock.h>
#include <Jolt/Physics/Collision/BroadPhase/BroadPhaseLayerInterfaceMask.h>
#include <Jolt/Physics/Collision/BroadPhase/ObjectVsBroadPhaseLayerFilterMask.h>
#include <Jolt/Physics/Collision/CastResult.h>
#include <Jolt/Physics/Collision/CollideShape.h>
#include <Jolt/Physics/Collision/CollisionCollectorImpl.h>
#include <Jolt/Physics/Collision/ContactListener.h>
#include <Jolt/Physics/Collision/NarrowPhaseQuery.h>
#include <Jolt/Physics/Collision/ObjectLayerPairFilterMask.h>
#include <Jolt/Physics/Collision/RayCast.h>
#include <Jolt/Physics/Collision/Shape/BoxShape.h>
#include <Jolt/Physics/Collision/Shape/CapsuleShape.h>
#include <Jolt/Physics/Collision/Shape/RotatedTranslatedShape.h>
#include <Jolt/Physics/Collision/Shape/SphereShape.h>
#include <Jolt/Physics/Collision/Shape/StaticCompoundShape.h>
#include <Jolt/Physics/PhysicsSystem.h>
#include <Jolt/RegisterTypes.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <cstdint>
#include <cstdio>
#include <deque>
#include <mutex>
#include <thread>
#include <unordered_map>
#include <vector>

#ifndef _WIN32
#include <csignal>
#include <pthread.h>
#endif

#ifdef _WIN32
#define PHYSICS_API extern "C" __declspec(dllexport)
#else
#define PHYSICS_API extern "C" __attribute__((visibility("default")))
#endif

using namespace JPH;

// Layout of the arrays shared with Squeak:
//   pose:  position xyz, rotation xyzw
//   shape: type, position xyz, rotation xyzw, three sizes
//          (box: half extents; sphere: radius; capsule: radius, half height without caps)
//   event: type, body, other body
//   change record: flags, body, motion type, layers, mask, shape count
//   change values: for each record, whatever its flags announce, in the order of the flags:
//          gravity xyz, pose, linear velocity, angular velocity, impulse, shapes
static constexpr int POSE_SIZE = 7;
static constexpr int SHAPE_SIZE = 11;
static constexpr int EVENT_SIZE = 3;
static constexpr int CONTACT_SIZE = 6;
static constexpr int VELOCITY_SIZE = 6;
static constexpr int RECORD_SIZE = 6;

static constexpr uint32_t LAYER_STATIC = 1;
static constexpr uint32_t LAYER_AREA = 1u << 31;
static constexpr uint32_t INVALID_BODY = BodyID::cInvalidBodyID;

static constexpr uint MAX_BODIES = 8192;
static constexpr uint MAX_BODY_PAIRS = 32768;
static constexpr uint MAX_CONTACTS = 16384;
static constexpr uint TEMP_MEMORY = 16 * 1024 * 1024;

// Jolt's default of 2 cm would report small objects as touching while they are visibly apart.
static constexpr float CONTACT_DISTANCE = 0.005f;

static constexpr int MAX_CATCH_UP_STEPS = 4;
static constexpr float MAX_TARGET_TIME = 0.1f;
static constexpr float MAX_KINEMATIC_SPEED = 1.0e6f;

using Clock = std::chrono::steady_clock;
using Seconds = std::chrono::duration<double>;
static constexpr Seconds PAUSE_AFTER{0.1};

enum MotionType { MOTION_STATIC, MOTION_KINEMATIC, MOTION_DYNAMIC, MOTION_AREA };
enum ShapeType { SHAPE_BOX, SHAPE_SPHERE, SHAPE_CAPSULE };
enum EventType { EVENT_ENDED, EVENT_STARTED };
enum ChangeFlag : uint32_t {
    CHANGE_DESTROY = 1,
    CHANGE_CREATE = 2,
    CHANGE_LAYERS = 4,
    CHANGE_GRAVITY = 8,
    CHANGE_POSE = 16,
    CHANGE_LINEAR_VELOCITY = 32,
    CHANGE_ANGULAR_VELOCITY = 64,
    CHANGE_IMPULSE = 128,
    CHANGE_SHAPES = 256,
    CHANGE_CONTACT = 512,
    CHANGE_FOLLOW = 1024
};

struct Pose {
    Vec3 position;
    Quat rotation;

    Pose operator*(const Pose &local) const { return {position + rotation * local.position, (rotation * local.rotation).Normalized()}; }
    bool operator==(const Pose &other) const { return position == other.position && rotation == other.rotation; }
};

static Pose readPose(const float *data) {
    return {Vec3(data[0], data[1], data[2]), Quat(data[3], data[4], data[5], data[6]).Normalized()};
}

static void writePose(const Pose &pose, float *data) {
    data[0] = pose.position.GetX();
    data[1] = pose.position.GetY();
    data[2] = pose.position.GetZ();
    data[3] = pose.rotation.GetX();
    data[4] = pose.rotation.GetY();
    data[5] = pose.rotation.GetZ();
    data[6] = pose.rotation.GetW();
}

static Vec3 readVector(const float *data) {
    return Vec3(data[0], data[1], data[2]);
}

static void writeVector(Vec3Arg vector, float *data) {
    data[0] = vector.GetX();
    data[1] = vector.GetY();
    data[2] = vector.GetZ();
}

static bool isPositive(float value) {
    return std::isfinite(value) && value > 0.0f;
}

// Answers a null reference for sizes that Jolt cannot represent.
static ShapeRefC createPrimitive(const float *data) {
    const float *size = data + 8;
    if (!isPositive(size[0])) return nullptr;

    ShapeSettings::ShapeResult result;
    switch (static_cast<int>(data[0])) {
        case SHAPE_BOX: {
            if (!isPositive(size[1]) || !isPositive(size[2])) return nullptr;
            Vec3 halfExtents(size[0], size[1], size[2]);
            // Jolt's default of 5 cm would turn small boxes into spheres.
            float convexRadius = std::min(cDefaultConvexRadius, 0.1f * halfExtents.ReduceMin());
            BoxShapeSettings settings(halfExtents, convexRadius);
            settings.SetEmbedded();
            result = settings.Create();
            break;
        }
        case SHAPE_SPHERE:
            return new SphereShape(size[0]);
        case SHAPE_CAPSULE:
            if (!isPositive(size[1])) return new SphereShape(size[0]);
            return new CapsuleShape(size[1], size[0]);
        default:
            return nullptr;
    }
    return result.IsValid() ? ShapeRefC(result.Get()) : nullptr;
}

static ShapeRefC createShape(int count, const float *data) {
    if (count < 1) return nullptr;

    StaticCompoundShapeSettings compound;
    compound.SetEmbedded();
    for (int i = 0; i < count; i++, data += SHAPE_SIZE) {
        ShapeRefC primitive = createPrimitive(data);
        if (primitive == nullptr) return nullptr;
        Pose pose = readPose(data + 1);
        if (count == 1) return new RotatedTranslatedShape(pose.position, pose.rotation, primitive);
        compound.AddShape(pose.position, pose.rotation, primitive);
    }
    ShapeSettings::ShapeResult result = compound.Create();
    return result.IsValid() ? ShapeRefC(result.Get()) : nullptr;
}

struct Change {
    uint32_t flags, body, motion, layers, mask;
    Vec3 gravity, linearVelocity, angularVelocity, impulse;
    Pose pose;
    ShapeRefC shape;

    bool has(ChangeFlag flag) const { return (flags & flag) != 0; }

    // Answers the values of the next change.
    const float *read(const uint32_t *record, const float *values) {
        flags = record[0], body = record[1], motion = record[2], layers = record[3], mask = record[4];
        if (has(CHANGE_GRAVITY)) gravity = readVector(values), values += 3;
        if (has(CHANGE_POSE)) pose = readPose(values), values += POSE_SIZE;
        if (has(CHANGE_LINEAR_VELOCITY)) linearVelocity = readVector(values), values += 3;
        if (has(CHANGE_ANGULAR_VELOCITY)) angularVelocity = readVector(values), values += 3;
        if (has(CHANGE_IMPULSE)) impulse = readVector(values), values += 3;
        if (has(CHANGE_SHAPES)) {
            shape = createShape(int(record[5]), values);
            values += record[5] * SHAPE_SIZE;
        }
        return values;
    }

    bool isValid() const {
        if (has(CHANGE_SHAPES) && shape == nullptr) return false;
        return !has(CHANGE_CREATE) || (has(CHANGE_POSE) && has(CHANGE_SHAPES) && motion <= MOTION_AREA);
    }
};

// Static bodies only match masks with the static bit, whatever their other layers are.
// Two areas match if at least one of them looks for areas.
class PairLayerFilter : public ObjectLayerPairFilterMask {
public:
    bool ShouldCollide(ObjectLayer layer1, ObjectLayer layer2) const override {
        uint32_t group1 = sGetGroup(layer1), group2 = sGetGroup(layer2);
        uint32_t mask1 = sGetMask(layer1), mask2 = sGetMask(layer2);
        if ((group1 & group2 & LAYER_AREA) != 0) return ((mask1 | mask2) & LAYER_AREA) != 0;
        if ((group1 & ~mask2 & LAYER_STATIC) != 0 || (group2 & ~mask1 & LAYER_STATIC) != 0) return false;
        return ObjectLayerPairFilterMask::ShouldCollide(layer1, layer2);
    }
};

static constexpr BroadPhaseLayer BROAD_PHASE_MOVING(0), BROAD_PHASE_FIXED(1);

class BroadPhaseFilter : public ObjectVsBroadPhaseLayerFilter {
public:
    bool ShouldCollide(ObjectLayer layer, BroadPhaseLayer broadPhaseLayer) const override {
        uint32_t mask = ObjectLayerPairFilterMask::sGetMask(layer);
        if (broadPhaseLayer == BROAD_PHASE_FIXED) return (mask & LAYER_STATIC) != 0;
        return (mask & ~LAYER_STATIC) != 0 || (ObjectLayerPairFilterMask::sGetGroup(layer) & LAYER_AREA) != 0;
    }
};

class QueryLayerFilter : public ObjectLayerFilter {
public:
    explicit QueryLayerFilter(uint32_t mask) : mask(mask) {}

    bool ShouldCollide(ObjectLayer layer) const override {
        return (ObjectLayerPairFilterMask::sGetGroup(layer) & mask) != 0;
    }

private:
    uint32_t mask;
};

// Reports one start and one end per body pair, however many sub-shapes touch.
class ContactTracker : public ContactListener {
public:
    void OnContactAdded(const Body &body1, const Body &body2, const ContactManifold &manifold, ContactSettings &) override {
        auto [entry, isNew] = pairs.try_emplace(keyFor(body1.GetID(), body2.GetID()));
        entry->second.contacts++;
        if (isNew) report(EVENT_STARTED, body1.GetID().GetIndexAndSequenceNumber(), body2.GetID().GetIndexAndSequenceNumber(), centerOf(manifold), manifold.mWorldSpaceNormal);
    }

    void OnContactRemoved(const SubShapeIDPair &contact) override {
        auto entry = pairs.find(keyFor(contact.GetBody1ID(), contact.GetBody2ID()));
        if (entry != pairs.end() && entry->second.contacts > 0) entry->second.contacts--;
    }

    // The next step reports the end of the contact if the bodies do not touch.
    void restore(uint32_t body, uint32_t other) { pairs.try_emplace(keyFor(BodyID(body), BodyID(other))); }

    void beforeStep(const BodyInterface &bodies) {
        for (auto &[key, pair] : pairs)
            pair.isAwake = bodies.IsActive(BodyID(firstBody(key))) || bodies.IsActive(BodyID(secondBody(key)));
    }

    // Jolt also drops the contacts of sleeping bodies. Those pairs still touch.
    void afterStep() {
        for (auto entry = pairs.begin(); entry != pairs.end();) {
            if (entry->second.contacts == 0 && entry->second.isAwake) {
                report(EVENT_ENDED, firstBody(entry->first), secondBody(entry->first));
                entry = pairs.erase(entry);
            } else {
                ++entry;
            }
        }
    }

    void bodyDestroyed(uint32_t body) {
        for (auto entry = pairs.begin(); entry != pairs.end();) {
            uint32_t first = firstBody(entry->first), second = secondBody(entry->first);
            if (first == body || second == body) {
                report(EVENT_ENDED, first, second);
                entry = pairs.erase(entry);
            } else {
                ++entry;
            }
        }
    }

    // The normal of a started contact points from the first to the second body.
    int fetch(int capacity, uint32_t *data, float *contacts) {
        int count = 0;
        for (; count < capacity && !events.empty(); count++, data += EVENT_SIZE, contacts += CONTACT_SIZE) {
            std::copy_n(events.front().data, EVENT_SIZE, data);
            std::copy_n(events.front().contact, CONTACT_SIZE, contacts);
            events.pop_front();
        }
        return count;
    }

private:
    struct Pair {
        int contacts = 0;
        bool isAwake = true;
    };
    struct Event {
        uint32_t data[EVENT_SIZE];
        float contact[CONTACT_SIZE];
    };

    static uint64_t keyFor(BodyID id1, BodyID id2) {
        uint32_t a = id1.GetIndexAndSequenceNumber(), b = id2.GetIndexAndSequenceNumber();
        return uint64_t(std::min(a, b)) << 32 | std::max(a, b);
    }
    static uint32_t firstBody(uint64_t key) { return uint32_t(key >> 32); }
    static uint32_t secondBody(uint64_t key) { return uint32_t(key); }

    static Vec3 centerOf(const ContactManifold &manifold) {
        Vec3 sum = Vec3::sZero();
        uint count = manifold.mRelativeContactPointsOn1.size();
        for (uint i = 0; i < count; i++)
            sum += manifold.mRelativeContactPointsOn1[i] + manifold.mRelativeContactPointsOn2[i];
        return Vec3(manifold.mBaseOffset) + sum / float(2 * count);
    }

    void report(uint32_t type, uint32_t body, uint32_t other, Vec3 point = Vec3::sZero(), Vec3 normal = Vec3::sZero()) {
        events.push_back({{type, body, other}, {point.GetX(), point.GetY(), point.GetZ(), normal.GetX(), normal.GetY(), normal.GetZ()}});
    }

    std::unordered_map<uint64_t, Pair> pairs;
    std::deque<Event> events;
};

class Simulation {
public:
    explicit Simulation(float stepRate) : stepTime(1.0f / stepRate), tempAllocator(TEMP_MEMORY) {
        broadPhaseLayers.ConfigureLayer(BROAD_PHASE_MOVING, ~LAYER_STATIC, LAYER_STATIC);
        broadPhaseLayers.ConfigureLayer(BROAD_PHASE_FIXED, LAYER_STATIC, 0);

        jobSystem.Init(cMaxPhysicsJobs);
        system.Init(MAX_BODIES, 0, MAX_BODY_PAIRS, MAX_CONTACTS, broadPhaseLayers, broadPhaseFilter, layerFilter);
        system.SetContactListener(&contacts);
        PhysicsSettings settings = system.GetPhysicsSettings();
        settings.mSpeculativeContactDistance = CONTACT_DISTANCE;
        system.SetPhysicsSettings(settings);

        lastSync = Clock::now();
        lastStep = lastSync;
        startThread();
    }

    ~Simulation() {
        {
            ApiLock lock(*this);
            isStopping = true;
        }
        wakeUp.notify_all();
        thread.join();

        for (auto &[id, state] : states) {
            interface().RemoveBody(BodyID(id));
            interface().DestroyBody(BodyID(id));
        }
    }

    // Everything happens under one lock, so no step sees only some of the changes.
    // The body of a change that failed becomes invalid.
    void applyChanges(std::vector<Change> &changes, float deltaTime) {
        ApiLock lock(*this);
        destroyBodies(changes);
        createBodies(changes);
        restoreContacts(changes);
        float targetTime = std::clamp(deltaTime, stepTime, MAX_TARGET_TIME);
        for (Change &change : changes) {
            if (change.has(CHANGE_GRAVITY)) setGravity(change.gravity);
            auto entry = states.find(change.body);
            if (entry == states.end()) continue;
            if (!change.has(CHANGE_CREATE)) updateBody(change, entry->second, targetTime);
            if (entry->second.motion == MOTION_DYNAMIC) updateMotion(BodyID(entry->first), change);
        }
        followBodies(changes);
    }

    int fetchPoses(int capacity, uint32_t *ids, float *poses) {
        ApiLock lock(*this);
        noteSync();
        float progress = float(std::clamp(Seconds(Clock::now() - lastStep).count() / stepTime, 0.0, 1.0));
        int count = 0;
        for (auto &[id, state] : states) {
            if (!state.hasMoved) continue;
            if (count == capacity) break;
            ids[count] = id;
            writePose(state.interpolated(progress), poses + count * POSE_SIZE);
            state.hasMoved = !(state.previous == state.current);
            count++;
        }
        return count;
    }

    int fetchEvents(int capacity, uint32_t *events, float *contactPoints) {
        ApiLock lock(*this);
        return contacts.fetch(capacity, events, contactPoints);
    }

    void getVelocities(int count, const uint32_t *ids, float *velocities) {
        ApiLock lock(*this);
        for (int i = 0; i < count; i++, velocities += VELOCITY_SIZE) {
            Vec3 linear = Vec3::sZero(), angular = Vec3::sZero();
            if (states.count(ids[i]) != 0) interface().GetLinearAndAngularVelocity(BodyID(ids[i]), linear, angular);
            writeVector(linear, velocities);
            writeVector(angular, velocities + 3);
        }
    }

    // The hit receives the point, the normal and the fraction of the ray.
    uint32_t raycast(Vec3Arg origin, Vec3Arg direction, uint32_t mask, float *hit) {
        ApiLock lock(*this);
        RRayCast ray(origin, direction);
        RayCastResult result;
        if (!system.GetNarrowPhaseQueryNoLock().CastRay(ray, result, {}, QueryLayerFilter(mask))) return INVALID_BODY;

        Vec3 point = ray.GetPointOnRay(result.mFraction);
        BodyLockRead body(system.GetBodyLockInterfaceNoLock(), result.mBodyID);
        writeVector(point, hit);
        writeVector(body.GetBody().GetWorldSpaceSurfaceNormal(result.mSubShapeID2, point), hit + 3);
        hit[6] = result.mFraction;
        return result.mBodyID.GetIndexAndSequenceNumber();
    }

    // Answers the total number of bodies, which can exceed the capacity.
    int overlap(const Shape *shape, const Pose &pose, uint32_t mask, int capacity, uint32_t *ids) {
        ApiLock lock(*this);
        AllHitCollisionCollector<CollideShapeCollector> collector;
        system.GetNarrowPhaseQueryNoLock().CollideShape(
            shape, Vec3::sReplicate(1.0f), RMat44::sRotationTranslation(pose.rotation, pose.position),
            CollideShapeSettings(), pose.position, collector, {}, QueryLayerFilter(mask));

        std::vector<uint32_t> found;
        for (const CollideShapeResult &hit : collector.mHits) found.push_back(hit.mBodyID2.GetIndexAndSequenceNumber());
        std::sort(found.begin(), found.end());
        found.erase(std::unique(found.begin(), found.end()), found.end());
        std::copy_n(found.begin(), std::min<size_t>(found.size(), std::max(capacity, 0)), ids);
        return int(found.size());
    }

private:
    struct BodyState {
        int motion = MOTION_STATIC;
        Pose previous, current;
        bool hasMoved = false;

        Pose target;
        float remainingTime = 0.0f;
        bool isMovingToTarget = false;

        uint32_t followed = INVALID_BODY;
        Pose offset;

        Pose interpolated(float progress) const {
            return {previous.position + progress * (current.position - previous.position),
                    previous.rotation.SLERP(current.rotation, progress).Normalized()};
        }
    };

    // The physics thread lets waiting callers go first, as std::mutex is not fair.
    class ApiLock {
    public:
        explicit ApiLock(Simulation &simulation) : lock(simulation.mutex, std::defer_lock) {
            simulation.waitingCalls++;
            lock.lock();
            simulation.waitingCalls--;
        }

    private:
        std::unique_lock<std::mutex> lock;
    };

    BodyInterface &interface() { return system.GetBodyInterfaceNoLock(); }

    void setGravity(Vec3Arg gravity) {
        system.SetGravity(gravity);
        for (auto &[id, state] : states)
            if (state.motion == MOTION_DYNAMIC) interface().ActivateBody(BodyID(id));
    }

    void destroyBodies(const std::vector<Change> &changes) {
        std::vector<BodyID> ids;
        std::vector<AABox> places;
        for (const Change &change : changes) {
            auto entry = states.find(change.body);
            if (!change.has(CHANGE_DESTROY) || entry == states.end()) continue;
            ids.emplace_back(change.body);
            if (entry->second.motion != MOTION_AREA) places.push_back(surroundingsOf(ids.back()));
            states.erase(entry);
            contacts.bodyDestroyed(change.body);
        }
        if (ids.empty()) return;
        interface().RemoveBodies(ids.data(), int(ids.size()));
        interface().DestroyBodies(ids.data(), int(ids.size()));
        for (const AABox &place : places) interface().ActivateBodiesInAABox(place, {}, {});
    }

    void createBodies(std::vector<Change> &changes) {
        std::vector<BodyID> ids;
        for (Change &change : changes) {
            if (!change.has(CHANGE_CREATE) || !change.isValid()) continue;
            const Body *body = interface().CreateBody(creationSettings(change));
            if (body == nullptr) continue;
            ids.push_back(body->GetID());
            change.body = body->GetID().GetIndexAndSequenceNumber();

            BodyState &state = states[change.body];
            state.motion = int(change.motion);
            state.previous = state.current = state.target = change.pose;
        }
        if (ids.empty()) return;
        BodyInterface::AddState addition = interface().AddBodiesPrepare(ids.data(), int(ids.size()));
        interface().AddBodiesFinalize(ids.data(), int(ids.size()), addition, EActivation::Activate);
    }

    // Contacts refer to the changes that created their bodies, which had no IDs before.
    void restoreContacts(const std::vector<Change> &changes) {
        for (const Change &change : changes) {
            if (!change.has(CHANGE_CONTACT) || std::max(change.body, change.motion) >= changes.size()) continue;
            uint32_t body = changes[change.body].body, other = changes[change.motion].body;
            if (states.count(body) != 0 && states.count(other) != 0) contacts.restore(body, other);
        }
    }

    // Like contacts, these refer to other changes. The pose of the area is then relative to the body.
    void followBodies(const std::vector<Change> &changes) {
        for (const Change &change : changes) {
            if (!change.has(CHANGE_FOLLOW) || std::max(change.body, change.motion) >= changes.size()) continue;
            uint32_t area = changes[change.body].body, body = changes[change.motion].body;
            auto entry = states.find(area);
            if (entry == states.end() || entry->second.motion != MOTION_AREA || states.count(body) == 0) continue;
            BodyState &state = entry->second;
            state.followed = body;
            state.offset = state.current;
            CollisionGroup group(sameGroupFilter, body, 0);
            interface().SetCollisionGroup(BodyID(area), group);
            interface().SetCollisionGroup(BodyID(body), group);
            follow(BodyID(area), state);
        }
    }

    void follow(BodyID id, BodyState &state) {
        if (states.count(state.followed) == 0) return;
        RVec3 position;
        Quat rotation;
        interface().GetPositionAndRotation(BodyID(state.followed), position, rotation);
        Pose pose = Pose{Vec3(position), rotation} * state.offset;
        if (!(pose == state.current)) placeArea(id, state, pose);
    }

    void placeArea(BodyID id, BodyState &state, const Pose &pose) {
        state.current = pose;
        interface().SetPositionAndRotation(id, pose.position, pose.rotation, EActivation::DontActivate);
    }

    static BodyCreationSettings creationSettings(const Change &change) {
        const EMotionType types[] = {EMotionType::Static, EMotionType::Kinematic, EMotionType::Dynamic, EMotionType::Kinematic};
        BodyCreationSettings settings(change.shape, change.pose.position, change.pose.rotation, types[change.motion],
                                      ObjectLayerPairFilterMask::sGetObjectLayer(change.layers, change.mask));
        settings.mIsSensor = change.motion == MOTION_AREA;
        if (change.motion == MOTION_KINEMATIC || change.motion == MOTION_AREA) {
            settings.mCollideKinematicVsNonDynamic = true;
            settings.mMaxLinearVelocity = MAX_KINEMATIC_SPEED;
            settings.mMaxAngularVelocity = MAX_KINEMATIC_SPEED;
        }
        return settings;
    }

    void updateBody(Change &change, BodyState &state, float targetTime) {
        BodyID id(change.body);
        if (change.has(CHANGE_SHAPES)) {
            if (change.isValid())
                setShape(id, change.shape);
            else
                change.body = INVALID_BODY;
        }
        if (change.has(CHANGE_LAYERS)) {
            interface().SetObjectLayer(id, ObjectLayerPairFilterMask::sGetObjectLayer(change.layers, change.mask));
            wakeNeighbours(id);
        }
        if (change.has(CHANGE_POSE)) {
            if (state.motion == MOTION_KINEMATIC) {
                state.target = change.pose;
                state.remainingTime = targetTime;
                state.isMovingToTarget = true;
            } else if (state.motion == MOTION_AREA) {
                state.followed = INVALID_BODY;
                interface().SetCollisionGroup(id, CollisionGroup());
                placeArea(id, state, change.pose);
            } else {
                teleport(id, state, change.pose);
            }
        }
    }

    void updateMotion(BodyID id, const Change &change) {
        if (change.has(CHANGE_LINEAR_VELOCITY)) interface().SetLinearVelocity(id, change.linearVelocity);
        if (change.has(CHANGE_ANGULAR_VELOCITY)) interface().SetAngularVelocity(id, change.angularVelocity);
        if (change.has(CHANGE_IMPULSE)) interface().AddImpulse(id, change.impulse);
    }

    void setShape(BodyID id, const Shape *shape) {
        wakeNeighbours(id);
        interface().SetShape(id, shape, true, EActivation::Activate);
        wakeNeighbours(id);
    }

    AABox surroundingsOf(BodyID id) {
        AABox bounds = interface().GetTransformedShape(id).GetWorldSpaceBounds();
        bounds.ExpandBy(Vec3::sReplicate(system.GetPhysicsSettings().mSpeculativeContactDistance));
        return bounds;
    }

    void wakeNeighbours(BodyID id) {
        if (states[id.GetIndexAndSequenceNumber()].motion == MOTION_AREA) return;
        interface().ActivateBodiesInAABox(surroundingsOf(id), {}, {});
    }

    void teleport(BodyID id, BodyState &state, const Pose &pose) {
        wakeNeighbours(id);
        interface().SetPositionAndRotation(id, pose.position, pose.rotation,
                                           state.motion == MOTION_STATIC ? EActivation::DontActivate : EActivation::Activate);
        wakeNeighbours(id);
        state.previous = state.current = pose;
        state.hasMoved = false;
    }

    void noteSync() {
        Clock::time_point now = Clock::now();
        bool wasPaused = now - lastSync > PAUSE_AFTER;
        lastSync = now;
        if (wasPaused) {
            lastStep = now - stepDuration();
            wakeUp.notify_all();
        }
    }

    Clock::duration stepDuration() const { return std::chrono::duration_cast<Clock::duration>(Seconds(stepTime)); }

    void startThread() {
#ifndef _WIN32
        // The VM's timer signals must keep going to its own threads.
        sigset_t all, previous;
        sigfillset(&all);
        pthread_sigmask(SIG_SETMASK, &all, &previous);
#endif
        thread = std::thread([this] { run(); });
#ifndef _WIN32
        pthread_sigmask(SIG_SETMASK, &previous, nullptr);
#endif
    }

    void run() {
        std::unique_lock lock(mutex);
        while (!isStopping) {
            Clock::time_point now = Clock::now();
            if (now - lastSync > PAUSE_AFTER) {
                wakeUp.wait(lock, [this] { return isStopping || Clock::now() - lastSync <= PAUSE_AFTER; });
                continue;
            }

            lastStep = std::max(lastStep, now - MAX_CATCH_UP_STEPS * stepDuration());
            Clock::time_point nextStep = lastStep + stepDuration();
            if (now < nextStep) {
                wakeUp.wait_until(lock, nextStep);
                continue;
            }

            step();
            lastStep = nextStep;

            lock.unlock();
            while (waitingCalls > 0) std::this_thread::yield();
            lock.lock();
        }
    }

    void step() {
        for (auto &[id, state] : states) {
            if (state.motion == MOTION_KINEMATIC) steerToTarget(BodyID(id), state);
            if (state.motion == MOTION_AREA) follow(BodyID(id), state);
        }

        contacts.beforeStep(interface());
        system.Update(stepTime, 1, &tempAllocator, &jobSystem);
        contacts.afterStep();

        for (auto &[id, state] : states) {
            if (state.motion != MOTION_DYNAMIC) continue;
            state.previous = state.current;
            RVec3 position;
            interface().GetPositionAndRotation(BodyID(id), position, state.current.rotation);
            state.current.position = Vec3(position);
            if (!(state.previous == state.current)) state.hasMoved = true;
        }
    }

    void steerToTarget(BodyID id, BodyState &state) {
        if (!state.isMovingToTarget) return;
        if (state.remainingTime <= 0.0f) {
            state.isMovingToTarget = false;
            interface().SetLinearAndAngularVelocity(id, Vec3::sZero(), Vec3::sZero());
            return;
        }
        float time = std::max(state.remainingTime, stepTime);
        interface().MoveKinematic(id, state.target.position, state.target.rotation, time);
        state.remainingTime = time - stepTime < 1.0e-5f ? 0.0f : time - stepTime;
    }

    const float stepTime;
    BroadPhaseLayerInterfaceMask broadPhaseLayers{2};
    BroadPhaseFilter broadPhaseFilter;
    PairLayerFilter layerFilter;
    // Lets bodies of the same group pass through each other.
    Ref<GroupFilter> sameGroupFilter = new GroupFilterTable();
    TempAllocatorImplWithMallocFallback tempAllocator;
    JobSystemSingleThreaded jobSystem;
    ContactTracker contacts;
    PhysicsSystem system;
    std::unordered_map<uint32_t, BodyState> states;

    std::mutex mutex;
    std::condition_variable wakeUp;
    std::atomic<int> waitingCalls{0};
    Clock::time_point lastSync, lastStep;
    bool isStopping = false;
    std::thread thread;
};

// Never destroyed on exit: static destruction would race with the physics thread.
static Simulation *simulation = nullptr;

#ifdef JPH_ENABLE_ASSERTS
static bool logFailedAssert(const char *expression, const char *message, const char *file, uint line) {
    fprintf(stderr, "Jolt assertion failed: %s:%u: %s %s\n", file, line, expression, message ? message : "");
    return false;
}
#endif

static void initializeJolt() {
    if (Factory::sInstance != nullptr) return;
    RegisterDefaultAllocator();
    JPH_IF_ENABLE_ASSERTS(AssertFailed = logFailedAssert;)
    Factory::sInstance = new Factory();
    RegisterTypes();
}

PHYSICS_API void physicsStop() {
    delete simulation;
    simulation = nullptr;
}

PHYSICS_API int physicsStart(float stepRate) {
    physicsStop();
    if (!isPositive(stepRate)) return 0;
    initializeJolt();
    simulation = new Simulation(stepRate);
    return 1;
}

// Writes the ID of each created body into its record, and an invalid ID into each record that failed.
PHYSICS_API void physicsPushChanges(int count, uint32_t *records, const float *values, float deltaTime) {
    if (!simulation) return;
    std::vector<Change> changes(std::max(count, 0));
    for (size_t i = 0; i < changes.size(); i++) values = changes[i].read(records + i * RECORD_SIZE, values);
    simulation->applyChanges(changes, deltaTime);
    for (size_t i = 0; i < changes.size(); i++) records[i * RECORD_SIZE + 1] = changes[i].body;
}

PHYSICS_API int physicsFetchPoses(int capacity, uint32_t *bodies, float *poses) {
    return simulation ? simulation->fetchPoses(capacity, bodies, poses) : 0;
}

PHYSICS_API int physicsFetchEvents(int capacity, uint32_t *events, float *contacts) {
    return simulation ? simulation->fetchEvents(capacity, events, contacts) : 0;
}

PHYSICS_API void physicsGetVelocities(int count, const uint32_t *bodies, float *velocities) {
    if (simulation) simulation->getVelocities(count, bodies, velocities);
}

PHYSICS_API uint32_t physicsRaycast(const float *ray, uint32_t mask, float *hit) {
    if (!simulation) return INVALID_BODY;
    return simulation->raycast(Vec3(ray[0], ray[1], ray[2]), Vec3(ray[3], ray[4], ray[5]), mask, hit);
}

PHYSICS_API int physicsOverlap(const float *shape, uint32_t mask, int capacity, uint32_t *bodies) {
    ShapeRefC primitive = createPrimitive(shape);
    if (!simulation || primitive == nullptr) return -1;
    return simulation->overlap(primitive, readPose(shape + 1), mask, capacity, bodies);
}
