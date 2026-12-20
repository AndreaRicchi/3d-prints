// Rose (sprinkler head) that pushes onto the spout of the green watering can.
// All sizes in mm. Printed with the face on the bed: z = 0 is the face with
// the holes, and the spout enters the socket from above.
//
// Export from the command line:
//   openscad -D 'part="shower"' -o stl/shower.stl watering_can_rose.scad

// shower | fine | fit | assembly | section | check
part = "assembly";

// ---------------------------------------------------------------------------
// 1. MEASUREMENTS
// ---------------------------------------------------------------------------

tip_d    = 12.3;   // end ring of the spout, outside: caliper
bore_d   = 8.0;    // hole of the spout: caliper
ring_len = 6;      // straight part of the end ring: scaled from the photos
back_at  = 8;      // this far behind the tip ...
back_d   = 16;     // ... the spout is this wide: the user's rough values

// Only for the dummy spout in the previews, scaled from the photos
far_at     = 40;
far_d      = 22;
spout_wall = 2;

// ---------------------------------------------------------------------------
// 2. CLEARANCES: set sock_clr from the "fit" test print
// ---------------------------------------------------------------------------

sock_clr  = 0.2;                        // added to tip_d for the socket bore
fit_tests = [0, 0.1, 0.2, 0.3, 0.4];    // the five sockets of the test strip

// ---------------------------------------------------------------------------
// 3. DESIGN
// ---------------------------------------------------------------------------

// One rose: [head diameter, hole diameter, rings of holes,
//            distance between holes in a ring (rounded to a whole number of
//            holes), outward tilt added per ring]
shower_rose = [45, 1.5, 3, 10, 6];
fine_rose   = [30, 1.0, 3, 3.6, 6];

// Total hole area as a share of the spout hole. Above 1 the head never fills
// and only the lowest holes dribble. Far below it the can empties slowly.
fill_min = 0.6;
fill_max = 1.0;

bed       = 250;   // usable size of the A1 bed
wall      = 1.6;   // head wall, measured square to the surface
face_t    = 1.2;   // plate with the holes
rim_h     = 3;     // straight edge of the head, below the 45 degree cone
edge_cham = 0.4;   // bottom edge, against elephant foot

grip_len  = 6;     // socket depth: not more than ring_len
sock_wall = 2;
mouth     = 0.8;   // 45 degree chamfer at the socket mouth
stop_t    = 1;     // length of the throat below the stop for the tip
throat_d  = bore_d;

sink      = 0.3;   // countersink of each hole on the bed side
hole_edge = 0.8;   // least plastic between two holes, and from a hole to the wall
hole_fn   = 16;

fit_base  = 1.2;   // plate of the test strip
fit_gap   = 3;     // between its sockets
fit_band  = 7;     // strip in front of the sockets, for the notches

e = 0.01;
$fn = 96;

// ---------------------------------------------------------------------------
// 4. CALCULATED LAYOUT
// ---------------------------------------------------------------------------

function sum(v, i = 0) = i == len(v) ? 0 : v[i] + sum(v, i + 1);

sock_ri = (tip_d + sock_clr) / 2;
sock_ro = sock_ri + sock_wall;

// Heights. The cone is 45 degrees, so a change in radius is the same change
// in height.
function head_r(c) = c[0] / 2;
function z_cone(c) = rim_h + head_r(c) - sock_ro;                         // outer cone meets the socket
function z_thr(c)  = rim_h + head_r(c) - wall * sqrt(2) - throat_d / 2;   // inner cone meets the throat
function z_stop(c) = z_thr(c) + stop_t;                                   // the spout tip rests here
function z_top(c)  = z_stop(c) + grip_len;
z_in = rim_h - wall * (sqrt(2) - 1);                                      // inner cone meets the inner wall

// Holes: one in the centre, then rings out to the edge of the face.
function ring_max(c)  = head_r(c) - wall - c[1] / 2 - sink - hole_edge;
function ring_r(c, i) = i * ring_max(c) / c[2];
function ring_n(c, i) = round(2 * PI * ring_r(c, i) / c[3]);
function ring_gap(c, i) = 2 * PI * ring_r(c, i) / ring_n(c, i);   // real distance in ring i
function holes(c)     = 1 + sum([for (i = [1:c[2]]) ring_n(c, i)]);
function fill(c)      = holes(c) * pow(c[1] / bore_d, 2);

roses = [shower_rose, fine_rose];

// ---------------------------------------------------------------------------
// 5. CHECKS
// ---------------------------------------------------------------------------

for (c = roses) {
    echo(head = c[0], hole = c[1], holes = holes(c), per_ring = [for (i = [1:c[2]]) ring_n(c, i)],
         fill = fill(c), height = z_top(c));
    assert(c[0] <= bed, "Head does not fit the bed");
    assert(fill(c) >= fill_min && fill(c) <= fill_max,
           str("Hole area is ", fill(c), " of the spout hole: change the hole distance of ", c));
    assert(ring_n(c, 1) >= 3, str("First ring has too few holes: ", c));
    assert(min([for (i = [1:c[2]]) ring_gap(c, i)]) - c[1] - 2 * sink >= hole_edge,
           str("Holes too close together in a ring: ", c));
    assert(ring_max(c) / c[2] - c[1] - 2 * sink >= hole_edge, str("Rings too close together: ", c));
    assert(head_r(c) - sock_ro >= 1, str("Head must be wider than the socket: ", c));
}
assert(grip_len <= ring_len, "Socket is deeper than the straight end ring");
assert(sock_wall - mouth >= 1, "Socket rim is too thin");
assert(z_in - face_t >= 0.8, "No room for water above the outer holes");
assert(throat_d <= bore_d + 0.01 && throat_d < tip_d + min(fit_tests) - 2,
       "Throat is too wide: the tip needs a stop to rest on");

// ---------------------------------------------------------------------------
// 6. PARTS
// ---------------------------------------------------------------------------

// What the socket removes, with its floor (the stop) at z = 0
module socket_bore(clr) {
    r = (tip_d + clr) / 2;
    cylinder(r = r, h = grip_len + e);
    translate([0, 0, grip_len - mouth]) cylinder(r1 = r, r2 = r + mouth + e, h = mouth + e);
}

// Half section of a rose, without socket bore and holes. No slope is flatter
// than 45 degrees.
module rose_2d(c) {
    r = head_r(c);
    polygon([
        [0, 0], [r - edge_cham, 0], [r, edge_cham], [r, rim_h],
        [sock_ro, z_cone(c)], [sock_ro, z_top(c)],
        [throat_d / 2, z_top(c)], [throat_d / 2, z_thr(c)],
        [r - wall, z_in], [r - wall, face_t], [0, face_t]]);
}

module at_holes(c) {
    union() { $tilt = 0; children(); }
    for (i = [1:c[2]]) {
        n = ring_n(c, i);
        for (k = [0:n - 1])
            rotate(360 * (k + i / 2) / n) translate([ring_r(c, i), 0, 0]) {
                $tilt = i * c[4];
                children();
            }
    }
}

// One hole at the origin. It leans so that the jet leaves outward. The
// polygon is drawn around the circle, so the hole is not smaller than d.
module hole(d) {
    rotate([0, -$tilt, 0])
        cylinder(d = d / cos(180 / hole_fn), h = 2 * (face_t + 1), center = true, $fn = hole_fn);
    translate([0, 0, -e])
        cylinder(d1 = d + 2 * sink + 2 * e, d2 = d, h = sink + e, $fn = hole_fn);
}

module rose(c) {
    difference() {
        rotate_extrude() rose_2d(c);
        translate([0, 0, z_stop(c)]) socket_bore(sock_clr);
        at_holes(c) hole(c[1]);
    }
}

// ---------------------------------------------------------------------------
// 7. TEST PRINT, PREVIEW AND COLLISION CHECK
// ---------------------------------------------------------------------------

// Five sockets like the one of the roses, each with another clearance.
// Socket number i has i notches in front of it.
module fit() {
    n = len(fit_tests);
    ro = (tip_d + max(fit_tests)) / 2 + sock_wall;
    pitch = 2 * ro + fit_gap;
    difference() {
        union() {
            translate([0, -ro - fit_band, 0]) cube([n * pitch, 2 * ro + fit_band, fit_base]);
            for (i = [0:n - 1]) translate([(i + 0.5) * pitch, 0, 0])
                cylinder(r = (tip_d + fit_tests[i]) / 2 + sock_wall, h = fit_base + grip_len);
        }
        for (i = [0:n - 1]) translate([(i + 0.5) * pitch, 0, 0]) {
            translate([0, 0, -e]) cylinder(d = throat_d, h = fit_base + 2 * e);
            translate([0, 0, fit_base]) socket_bore(fit_tests[i]);
            for (k = [0:i]) translate([(k - i / 2) * 3 - 0.75, -ro - fit_band - e, -e])
                cube([1.5, 3 + e, fit_base + 2 * e]);
        }
    }
}

// Dummy spout: tip at z = 0, the can is above it. Straight, the real one bends.
module spout() {
    rotate_extrude() polygon([
        [bore_d / 2, 0], [tip_d / 2, 0], [tip_d / 2, ring_len], [back_d / 2, back_at],
        [far_d / 2, far_at], [far_d / 2 - spout_wall, far_at], [bore_d / 2, ring_len]]);
}

// A rose on the spout, turned over so that the face with the holes is up.
module mounted(c) {
    translate([0, 0, z_top(c)]) rotate([180, 0, 0]) {
        color("seagreen") rose(c);
        color("darkseagreen") translate([0, 0, z_stop(c)]) spout();
    }
}

module assembly()
    for (i = [0:len(roses) - 1]) translate([i * 60, 0, 0]) mounted(roses[i]);

// The spout is lifted by 0.05 so that the tip resting on the stop does not count.
module check()
    for (i = [0:len(roses) - 1]) translate([i * 60, 0, 0]) intersection() {
        rose(roses[i]);
        translate([0, 0, z_stop(roses[i]) + 0.05]) spout();
    }

if (part == "shower") rose(shower_rose);
else if (part == "fine") rose(fine_rose);
else if (part == "fit") fit();
else if (part == "check") check();
else if (part == "assembly") assembly();
else if (part == "section") difference() {
    assembly();
    translate([-100, -200, -100]) cube([300, 200, 200]);
}
else assert(false, str("Unknown part: ", part));
