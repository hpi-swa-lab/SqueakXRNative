// Checks the physics C API without Squeak: cmake --build build --target physicscheck
#include <algorithm>
#include <chrono>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <functional>
#include <map>
#include <string>
#include <thread>
#include <utility>
#include <vector>

extern "C" {
int physicsStart(float stepRate);
void physicsStop();
void physicsPushChanges(int count, uint32_t *records, const float *values, float deltaTime);
int physicsFetchPoses(int capacity, uint32_t *bodies, float *poses);
int physicsFetchEvents(int capacity, uint32_t *events, float *contacts);
void physicsGetVelocities(int count, const uint32_t *bodies, float *velocities);
uint32_t physicsRaycast(const float *ray, uint32_t mask, float *hit);
int physicsOverlap(const float *shape, uint32_t mask, int capacity, uint32_t *bodies);
}

static const uint32_t ALL = 0xffffffff, NONE = 0xffffffff;
static const float FRAME = 1.0f / 72.0f;
enum { STATIC, KINEMATIC, DYNAMIC, AREA };
enum { DESTROY = 1, CREATE = 2, LAYERS = 4, GRAVITY = 8, POSE = 16, LINEAR = 32, ANGULAR = 64, IMPULSE = 128, SHAPES = 256, CONTACT = 512, FOLLOW = 1024 };

struct Vec { float x, y, z; };
struct Contact { Vec point, normal; };
static int failures = 0;
static std::map<uint32_t, Vec> positions;
static std::map<uint32_t, int> started, ended;
static std::map<uint32_t, Contact> touched;

static void check(bool condition, const char *name) {
    printf("%s  %s\n", condition ? "ok  " : "FAIL", name);
    if (!condition) failures++;
}

struct Batch {
    std::vector<uint32_t> records;
    std::vector<float> values;

    Batch &add(uint32_t flags, uint32_t body, std::vector<float> data = {}, uint32_t motion = 0, uint32_t layers = 0,
               uint32_t mask = 0, uint32_t shapeCount = 0) {
        records.insert(records.end(), {flags, body, motion, layers, mask, shapeCount});
        values.insert(values.end(), data.begin(), data.end());
        return *this;
    }

    Batch &box(int motion, Vec at, Vec half, uint32_t layers = 2, uint32_t mask = ALL, uint32_t flags = 0, std::vector<float> extra = {}) {
        std::vector<float> data = {at.x, at.y, at.z, 0, 0, 0, 1};
        data.insert(data.end(), extra.begin(), extra.end());
        data.insert(data.end(), {0, 0, 0, 0, 0, 0, 0, 1, half.x, half.y, half.z});
        return add(CREATE | LAYERS | POSE | SHAPES | flags, NONE, data, motion, motion == STATIC ? layers | 1 : layers, mask, 1);
    }

    uint32_t body(size_t index) const { return records[index * 6 + 1]; }

    uint32_t push() {
        physicsPushChanges(int(records.size() / 6), records.data(), values.data(), FRAME);
        return records.empty() ? NONE : body(0);
    }
};

static uint32_t box(int motion, Vec at, Vec half, uint32_t layers = 2, uint32_t mask = ALL) {
    uint32_t id = Batch().box(motion, at, half, layers, mask).push();
    positions[id] = at;
    return id;
}

static void destroy(uint32_t body) { Batch().add(DESTROY, body).push(); }
static void setGravity(Vec to) { Batch().add(GRAVITY, NONE, {to.x, to.y, to.z}).push(); }

static void getVelocity(uint32_t body, float *velocity) { physicsGetVelocities(1, &body, velocity); }

static void pullResults() {
    uint32_t ids[256], events[64 * 3];
    float poses[256 * 7], contacts[64 * 6];
    int count = physicsFetchPoses(256, ids, poses);
    for (int i = 0; i < count; i++) positions[ids[i]] = {poses[i * 7], poses[i * 7 + 1], poses[i * 7 + 2]};
    while ((count = physicsFetchEvents(64, events, contacts)) > 0)
        for (int i = 0; i < count; i++)
            for (int side = 1; side <= 2; side++) {
                uint32_t body = events[i * 3 + side];
                (events[i * 3] ? started : ended)[body]++;
                const float *contact = contacts + i * 6, sign = side == 1 ? -1.0f : 1.0f;
                if (events[i * 3])
                    touched[body] = {{contact[0], contact[1], contact[2]}, {sign * contact[3], sign * contact[4], sign * contact[5]}};
            }
}

static void run(float seconds, std::function<void()> perFrame = [] {}) {
    for (int i = 0; i < seconds / FRAME; i++) {
        pullResults();
        perFrame();
        std::this_thread::sleep_for(std::chrono::duration<float>(FRAME));
    }
    pullResults();
}

static void begin() {
    positions.clear(), started.clear(), ended.clear(), touched.clear();
    physicsStart(120);
}

static void moveTo(uint32_t body, Vec to) {
    Batch().add(POSE, body, {to.x, to.y, to.z, 0, 0, 0, 1}).push();
}

static void checkFallAndSleep() {
    begin();
    uint32_t floor = box(STATIC, {0, -0.5f, 0}, {5, 0.5f, 5});
    uint32_t cube = box(DYNAMIC, {0, 0.5f, 0}, {0.05f, 0.05f, 0.05f});
    run(2);
    printf("      resting height %.4f\n", positions[cube].y);
    check(std::abs(positions[cube].y - 0.05f) < 0.006f, "a small box rests on the floor");
    check(started[cube] == 1 && ended[cube] == 0, "falling asleep does not end the contact");
    Batch().add(IMPULSE, cube, {0, 2, 0}).push();
    run(0.1f);
    check(started[cube] == 1 && ended[cube] == 1, "leaving the floor after waking ends the contact");
    run(1.5f);
    check(started[cube] == 2, "landing again starts a second contact");
    destroy(cube);
    pullResults();
    check(ended[floor] == 2, "destroying a body ends its contacts");
}

static void checkNeighboursWake() {
    begin();
    uint32_t floor = box(STATIC, {0, -0.5f, 0}, {5, 0.5f, 5});
    uint32_t cube = box(DYNAMIC, {0, 0.05f, 0}, {0.05f, 0.05f, 0.05f});
    run(1.5f);
    destroy(floor);
    run(0.5f);
    check(positions[cube].y < -0.5f, "a sleeping body falls once its floor is gone");
}

static void checkSmallObjects() {
    begin();
    box(STATIC, {0, -0.5f, 0}, {5, 0.5f, 5});
    std::vector<uint32_t> stack;
    for (int i = 0; i < 6; i++) stack.push_back(box(DYNAMIC, {0, 0.05f + i * 0.1f, 0}, {0.05f, 0.05f, 0.05f}));
    uint32_t hovering = box(KINEMATIC, {1, 0.06f, 0}, {0.05f, 0.05f, 0.05f});
    run(2);
    check(started[hovering] == 0, "a body 1 cm above the floor does not touch it");
    printf("      top of six stacked boxes at %.3f, %.3f\n", positions[stack[5]].x, positions[stack[5]].y);
    check(std::abs(positions[stack[5]].y - 0.55f) < 0.02f && std::abs(positions[stack[5]].x) < 0.01f, "small boxes stack");
}

static void checkMasks() {
    begin();
    box(STATIC, {0, -0.5f, 0}, {5, 0.5f, 5});
    const uint32_t high = 1u << 31, other = 1u << 30;
    uint32_t lower = box(DYNAMIC, {0, 0.1f, 0}, {0.1f, 0.1f, 0.1f}, high, 1 | high);
    uint32_t through = box(DYNAMIC, {0, 0.6f, 0}, {0.1f, 0.1f, 0.1f}, other, ALL);
    uint32_t stacked = box(DYNAMIC, {0, 1.0f, 0}, {0.1f, 0.1f, 0.1f}, high, 1 | high);
    run(1.5f);
    check(std::abs(positions[through].y - 0.1f) < 0.02f, "one excluding mask is enough to pass through");
    check(positions[stacked].y > 0.25f && positions[lower].y > 0.08f, "matching high layers collide");
}

static void checkCompound() {
    begin();
    uint32_t floor = box(STATIC, {0, -0.5f, 0}, {5, 0.5f, 5});
    std::vector<float> shapes = {0, -0.3f, 0, 0, 0, 0, 0, 1, 0.1f, 0.1f, 0.1f,
                      1, 0.3f, 0, 0, 0, 0, 0, 1, 0.1f, 0, 0,
                      2, 0, 0, 0.3f, 0, 0, 0, 1, 0.05f, 0.05f, 0};
    std::vector<float> values = {0, 0.3f, 0, 0, 0, 0, 1};
    values.insert(values.end(), shapes.begin(), shapes.end());
    uint32_t table = Batch().add(CREATE | LAYERS | POSE | SHAPES, NONE, values, DYNAMIC, 2, ALL, 3).push();
    run(1);
    check(started[table] == 1 && ended[table] == 0 && started[floor] == 1, "a pair is reported once for several shapes");
    check(Batch().add(SHAPES, table, {shapes.begin(), shapes.begin() + 11}, 0, 0, 0, 1).push() == table, "shapes can be replaced");
    check(Batch().add(SHAPES, table, {0, 0, 0, 0, 0, 0, 0, 1, 0, 1, 1}, 0, 0, 0, 1).push() == NONE, "empty shapes are refused");
}

static void checkKinematic() {
    begin();
    setGravity({0, 0, 0});
    uint32_t pusher = box(KINEMATIC, {0, 0, 0}, {0.1f, 0.1f, 0.1f});
    float x = 0, fastest = 0, slowest = 1e9f, velocity[6];
    int frame = 0;
    run(1, [&] {
        x += FRAME;
        moveTo(pusher, {x, 0, 0});
        getVelocity(pusher, velocity);
        if (++frame > 10) fastest = std::max(fastest, velocity[0]), slowest = std::min(slowest, velocity[0]);
    });
    printf("      velocity for 1 m/s between %.2f and %.2f\n", slowest, fastest);
    check(fastest < 2.0f, "kinematic velocity follows the pushed motion");
    run(0.2f);
    getVelocity(pusher, velocity);
    check(velocity[0] == 0, "a kinematic body stops at its target");
    float ray[] = {x, 5, 0, 0, -10, 0}, hit[7];
    check(physicsRaycast(ray, ALL, hit) == pusher, "a kinematic body reaches its target");
    uint32_t ball = box(DYNAMIC, {x + 0.3f, 0, 0}, {0.1f, 0.1f, 0.1f});
    run(0.5f, [&] { x += FRAME; moveTo(pusher, {x, 0, 0}); });
    printf("      pushed ball %.3f ahead, contacts started %d, ended %d\n", positions[ball].x - x, started[ball], ended[ball]);
    check(positions[ball].x > x + 0.15f && started[ball] >= 1, "a kinematic body pushes dynamic ones");
}

static void checkQueries() {
    begin();
    uint32_t wall = box(STATIC, {0, 0, -2}, {1, 1, 0.5f}, 4);
    float ray[] = {0, 0, 0, 0, 0, -10}, hit[7];
    check(physicsRaycast(ray, ALL, hit) == wall && std::abs(hit[2] + 1.5f) < 1e-4f && hit[5] > 0.99f && std::abs(hit[6] - 0.15f) < 1e-4f,
          "a raycast answers point, normal and fraction");
    check(physicsRaycast(ray, 4, hit) == wall, "a mask without the static bit finds a static body");
    check(physicsRaycast(ray, 8, hit) == NONE, "a raycast respects its mask");
    float sphere[] = {1, 0, 0, -1, 0, 0, 0, 1, 0.6f, 0, 0};
    uint32_t found[4];
    check(physicsOverlap(sphere, ALL, 4, found) == 1 && found[0] == wall, "an overlap finds the wall");
    check(physicsOverlap(sphere, 8, 4, found) == 0, "an overlap respects its mask");
}

static void checkPause() {
    begin();
    uint32_t cube = box(DYNAMIC, {0, 0, 0}, {0.1f, 0.1f, 0.1f});
    run(0.1f);
    std::this_thread::sleep_for(std::chrono::milliseconds(700));
    float velocity[6];
    getVelocity(cube, velocity);
    check(velocity[1] > -3.5f, "physics pauses without a sync");
    run(0.2f);
    float later[6];
    getVelocity(cube, later);
    check(later[1] < velocity[1] - 1, "physics resumes with the next sync");
}

static void checkTeleport() {
    begin();
    setGravity({0, 0, 0});
    uint32_t cube = box(DYNAMIC, {0, 0, 0}, {0.1f, 0.1f, 0.1f});
    moveTo(cube, {3, 0, 0});
    float ray[] = {3, 5, 0, 0, -10, 0}, hit[7];
    check(physicsRaycast(ray, ALL, hit) == cube, "a dynamic body teleports at once");
    Batch().add(LINEAR, cube, {1, 0, 0}).push();
    run(0.5f);
    check(positions[cube].x > 3.3f && positions[cube].x < 3.7f, "a set velocity moves the body");
}

static void checkVelocities() {
    begin();
    setGravity({0, 0, 0});
    Batch batch;
    for (int i = 0; i < 3; i++)
        batch.box(DYNAMIC, {float(i), 0, 0}, {0.1f, 0.1f, 0.1f}, 2, ALL, LINEAR | ANGULAR, {0, float(i), 0, 0, 0, 1});
    batch.push();
    const uint32_t ids[] = {batch.body(2), NONE, batch.body(1)};
    float velocities[18];
    physicsGetVelocities(3, ids, velocities);
    check(velocities[1] > 1.9f && velocities[13] > 0.9f && velocities[13] < 1.1f && velocities[17] > 0.9f,
          "velocities arrive in the requested order");
    check(std::all_of(velocities + 6, velocities + 12, [](float value) { return value == 0; }), "an unknown body has no velocity");
}

static void checkRestoredContacts() {
    begin();
    const Vec half = {0.1f, 0.1f, 0.1f};
    Batch batch;
    batch.box(STATIC, {0, -0.5f, 0}, {5, 0.5f, 5})
        .box(DYNAMIC, {0, 0.099f, 0}, half)
        .box(DYNAMIC, {1, 2, 0}, half)
        .add(CONTACT, 0, {}, 1)
        .add(CONTACT, 1, {}, 0)
        .add(CONTACT, 2, {}, 0)
        .add(CONTACT, 2, {}, 99)
        .push();
    uint32_t resting = batch.body(1), falling = batch.body(2);
    run(0.2f);
    check(started[resting] == 0 && ended[resting] == 0, "a restored contact is not reported again");
    check(started[falling] == 0 && ended[falling] == 1, "a restored contact ends if the bodies are apart");
    Batch().add(IMPULSE, resting, {0, 20, 0}).push();
    run(0.2f);
    check(ended[resting] == 1, "a restored contact ends once the body leaves");
}

static const uint32_t AREA_LAYER = 1u << 31, MOVING = ALL & ~AREA_LAYER & ~1u;

static bool isNear(Vec a, Vec b, float tolerance) {
    return std::abs(a.x - b.x) < tolerance && std::abs(a.y - b.y) < tolerance && std::abs(a.z - b.z) < tolerance;
}

static void checkContactPoints() {
    begin();
    uint32_t floor = box(STATIC, {0, -0.5f, 0}, {5, 0.5f, 5});
    uint32_t cube = box(DYNAMIC, {2, 0.3f, 1}, {0.05f, 0.05f, 0.05f});
    run(0.6f);
    check(isNear(touched[cube].point, {2, 0, 1}, 0.03f), "a contact starts where the bodies touch");
    check(isNear(touched[cube].normal, {0, 1, 0}, 0.01f), "the normal points from the floor to the box");
    check(isNear(touched[floor].normal, {0, -1, 0}, 0.01f), "the other body gets the opposite normal");
    uint32_t area = box(AREA, {-2, 1, 0}, {0.5f, 0.5f, 0.5f});
    box(DYNAMIC, {-2, 2, 0}, {0.05f, 0.05f, 0.05f});
    run(0.5f);
    check(isNear(touched[area].point, {-2, 1.5f, 0}, 0.1f), "a body enters an area where it touches its surface");
}

static void checkAreas() {
    begin();
    box(STATIC, {0, -0.5f, 0}, {5, 0.5f, 5});
    uint32_t area = box(AREA, {0, 0.3f, 0}, {0.3f, 0.3f, 0.3f}, AREA_LAYER, MOVING);
    uint32_t falling = box(DYNAMIC, {0, 1, 0}, {0.05f, 0.05f, 0.05f}, 2, 1 | AREA_LAYER);
    uint32_t blind = box(AREA, {0, 0.3f, 0}, {0.2f, 0.2f, 0.2f}, AREA_LAYER, 0);
    run(2);
    check(started[falling] == 2 && started[area] == 1, "a falling body enters the area and lands");
    check(std::abs(positions[falling].y - 0.05f) < 0.021f, "an area does not stop bodies");
    check(ended[area] == 0, "a body that falls asleep stays in the area");
    check(started[blind] == 0, "an area ignores what its mask leaves out");
    float ray[] = {0, 5, 0, 0, -10, 0}, hit[7];
    check(physicsRaycast(ray, ALL & ~AREA_LAYER, hit) == falling, "queries can leave out areas");
    uint32_t late = box(AREA, {0, 0.1f, 0}, {0.3f, 0.3f, 0.3f}, AREA_LAYER, MOVING | AREA_LAYER);
    run(0.1f);
    check(started[late] == 3, "a new area finds sleeping bodies and other areas");
    moveTo(area, {3, 0.3f, 0});
    run(0.1f);
    check(ended[area] == 2, "moving an area away ends its contacts");
    destroy(late);
    pullResults();
    check(ended[late] == 3, "destroying an area ends its contacts");
    uint32_t sees = box(AREA, {-3, 0.1f, 0}, {0.3f, 0.3f, 0.3f}, AREA_LAYER, 1);
    run(0.1f);
    check(started[sees] == 1, "an area can look for static bodies");
}

static void checkFollowingAreas() {
    begin();
    setGravity({0, 0, 0});
    const Vec half = {0.1f, 0.1f, 0.1f};
    Batch batch;
    batch.box(AREA, {1, 0, 0}, half, AREA_LAYER, MOVING)
        .box(DYNAMIC, {0, 0, 0}, half, 2, ALL, LINEAR | ANGULAR, {0, 2, 0, 0, 0, 0})
        .box(DYNAMIC, {1, 1, 0}, half)
        .box(AREA, {0, 0, 0}, {0.3f, 0.3f, 0.3f}, AREA_LAYER, MOVING)
        .add(FOLLOW, 0, {}, 1)
        .add(FOLLOW, 3, {}, 1)
        .push();
    uint32_t area = batch.body(0), carrier = batch.body(1), target = batch.body(2), around = batch.body(3);
    run(0.3f);
    check(started[carrier] == 0 && started[around] == 0, "an area ignores the body that it follows");
    run(0.7f);
    check(started[area] == 1 && ended[area] == 1 && started[target] == 1, "an area follows its body past another one");

    Batch turned;
    turned.add(POSE | ANGULAR | LINEAR, carrier, {0, 0, 0, 0, 0, 0.70710678f, 0.70710678f, 0, 0, 0, 0, 0, 0}).push();
    box(DYNAMIC, {0, 1, 0}, half);
    run(0.2f);
    check(started[area] == 2, "an area turns with its body");

    Batch replaced;
    replaced.box(KINEMATIC, {4, 0, 0}, half).add(DESTROY, carrier).add(POSE, area, {1, 0, 0, 0, 0, 0, 1}).add(FOLLOW, 2, {}, 0).push();
    uint32_t next = box(DYNAMIC, {5, 0, 0}, half);
    run(0.2f);
    check(started[next] == 1, "an area can follow a body that replaces its own");
    moveTo(area, {5, 5, 0});
    uint32_t free = box(DYNAMIC, {5, 5, 0}, half);
    run(0.2f);
    check(started[free] == 1 && ended[next] == 1, "an area can stop following");
}

static void checkBatches() {
    begin();
    Batch batch;
    const Vec half = {0.1f, 0.1f, 0.1f};
    batch.add(GRAVITY, NONE, {0, 0, 0})
        .box(DYNAMIC, {0, 0, 0}, half, 2, ALL, LINEAR | ANGULAR | IMPULSE, {1, 0, 0, 0, 2, 0, 0, 0, 8})
        .box(DYNAMIC, {5, 0, 0}, {0, 1, 1})
        .box(STATIC, {10, 0, 0}, half)
        .push();
    float velocity[6];
    getVelocity(batch.body(1), velocity);
    check(velocity[0] > 0.9f && velocity[2] > 0.9f && velocity[4] > 1.9f, "a new body starts with its velocity and impulse");
    check(batch.body(2) == NONE && batch.body(3) != NONE, "an invalid body does not affect the rest of its batch");

    uint32_t old = batch.body(3);
    Batch replacement;
    replacement.box(KINEMATIC, {10, 0, 0}, half).add(DESTROY, old).add(IMPULSE, old, {1, 0, 0}).add(DESTROY, old).push();
    float ray[] = {10, 5, 0, 0, -10, 0}, hit[7];
    check(physicsRaycast(ray, ALL, hit) == replacement.body(0) && replacement.body(0) != old, "a batch replaces a body");
    check(started.empty(), "a replaced body does not touch its replacement");
}

static double millisecondsFor(std::function<void()> work) {
    auto start = std::chrono::steady_clock::now();
    work();
    return std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
}

static void measureBatches() {
    const int count = 1000;
    auto place = [](int i) { return Vec{float(i % 32) * 0.5f, 1.0f + float(i / 32) * 0.5f, 0}; };
    for (bool isBatched : {false, true}) {
        double creating = 1e9, destroying = 1e9;
        for (int round = 0; round < 5; round++) {
            begin();
            std::vector<Batch> batches(isBatched ? 1 : count);
            for (int i = 0; i < count; i++) batches[isBatched ? 0 : i].box(DYNAMIC, place(i), {0.1f, 0.1f, 0.1f});
            creating = std::min(creating, millisecondsFor([&] { for (Batch &batch : batches) batch.push(); }));
            std::vector<Batch> removals(batches.size());
            for (int i = 0; i < count; i++) removals[isBatched ? 0 : i].add(DESTROY, isBatched ? batches[0].body(i) : batches[i].body(0));
            destroying = std::min(destroying, millisecondsFor([&] { for (Batch &batch : removals) batch.push(); }));
        }
        printf("      %d bodies %s: created in %.2f ms, destroyed in %.2f ms\n", count,
               isBatched ? "in one batch" : "one at a time", creating, destroying);
    }
}

static void measureCalls() {
    begin();
    box(STATIC, {0, -0.5f, 0}, {20, 0.5f, 20});
    for (int i = 0; i < 200; i++) box(DYNAMIC, {float(i % 10) * 0.3f, 0.2f + float(i / 10) * 0.3f, float(i % 7) * 0.1f}, {0.1f, 0.1f, 0.1f});
    double longest = 0, total = 0;
    int calls = 0;
    run(2, [&] {
        auto start = std::chrono::steady_clock::now();
        float velocity[6];
        getVelocity(0, velocity);
        double time = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - start).count();
        longest = std::max(longest, time), total += time, calls++;
    });
    printf("      200 boxes: a call takes %.3f ms on average, %.3f ms at most\n", total / calls, longest);
    check(longest < 8, "calls wait for one step at most");
}

// Runs all checks, or only the ones named as arguments.
int main(int argc, char **argv) {
    const std::vector<std::pair<std::string, void (*)()>> checks = {
        {"sleep", checkFallAndSleep}, {"neighbours", checkNeighboursWake}, {"small", checkSmallObjects},
        {"masks", checkMasks},        {"compound", checkCompound},         {"kinematic", checkKinematic},
        {"queries", checkQueries},    {"pause", checkPause},               {"teleport", checkTeleport},
        {"batches", checkBatches},    {"velocities", checkVelocities},     {"contacts", checkRestoredContacts},
        {"areas", checkAreas},        {"following", checkFollowingAreas}, {"points", checkContactPoints},
        {"batchtime", measureBatches}, {"calltime", measureCalls}};
    const std::vector<std::string> chosen(argv + 1, argv + argc);
    for (auto &[name, run] : checks)
        if (chosen.empty() || std::find(chosen.begin(), chosen.end(), name) != chosen.end()) run();
    physicsStop();
    physicsStop();
    printf(failures ? "%d checks failed\n" : "all checks passed\n", failures);
    return failures != 0;
}
