// Sliding-lid box for the iFixit 54-bit kit plus three extra tools.
// All sizes in mm. x = left/right, y = front to back, z = up.
//
// Export from the command line:
//   openscad -D 'part="body"' -o stl/body.stl ifixit_box.scad

// body | lid | assembly | fit | outline | check
part = "body";

// ---------------------------------------------------------------------------
// 1. MEASUREMENTS
//    Total lengths and end diameters are caliper values. Section lengths are
//    scaled from the caliper photos.
// ---------------------------------------------------------------------------

bit_af     = 4;    // bit shank, across the flats
bit_len    = 28;   // longest of the 48 short bits; sets the box height
bit_head   = 7;    // widest bit head (6 mm hex, corner to corner)

nut_len    = 35.5; // longest nut driver
nut_d      = 7;    // widest nut driver

adapter_len = 25;
adapter_w   = 7.4; // 1/4 inch hex, corner to corner

// Tools: one [length, width, height, sideways offset] entry per section,
// listed from the left end to the right end of the pocket.
silver_driver = [[47, 7.4, 7.4, 0], [90, 10.6, 10.6, 0], [7.2, 14.8, 14.8, 0]];
extension     = [[148.2, 9.2, 9.2, 0]];
black_driver  = [[19.5, 6.9, 6.9, 0], [82.4, 14, 14, 0], [12.6, 15.8, 15.8, 0]];
tweezers      = [[25, 18, 6.5, -4.6], [100.2, 8.8, 5, 0]];  // logo up, tip cover on
spudger       = [[131.4, 6.2, 6.2, 0]];

// Bit names, as seen from the front: first line is the back row.
// P = pentalobe (star), TRI = triangle, plain numbers = flat blade (0.8 = pin).
bit_names = [
    ["H3.0", "H3.5", "H4.0", "H4.5", "H5.0", "H6.0", "H0.7", "H0.9", "H1.3", "H1.5", "H2.0", "H2.5"],
    ["P2",   "P5",   "P6",   "SQ0",  "SQ1",  "SQ2",  "T9",   "T10",  "T15",  "T20",  "Y0",   "Y1"],
    ["T3",   "T4",   "T5",   "T6",   "T7",   "T8",   "3.5",  "4.0",  "J000", "J00",  "J0",   "J1"],
    ["PH000", "PH00", "PH0", "PH1",  "PH2",  "TRI3", "0.8",  "1.0",  "1.5",  "2.0",  "2.5",  "3.0"],
];

// Nut drivers, left to right: front row, then the row behind it. MAG = magnet.
nut_names = [["2.5", "3", "3.5"], ["4", "5", "MAG"]];

// ---------------------------------------------------------------------------
// 2. CLEARANCES: set these from the "fit" and "outline" test prints
// ---------------------------------------------------------------------------

bit_clr  = 0.3;    // added to bit_af for the hex holes
tool_clr = 0.5;    // around each tool, per side
lid_clr  = 0.35;   // between lid and groove, per side
lid_gap  = 0.6;    // between the closed lid and the bits and tools

// ---------------------------------------------------------------------------
// 3. DESIGN
// ---------------------------------------------------------------------------

bed        = 250;  // usable size of the A1 bed
wall       = 4.5;
floor_t    = 2;
corner_r   = 4;

hole_depth  = 13;
bit_pitch_x = 12;
bit_pitch_y = 14;
bit_front   = 16;  // front wall to first row of bits; less hides the front names behind the wall
bit_back    = 8;   // last row of bits to the tool area

proud    = 4;      // how far tools stick up above the surface
tool_gap = 3;      // between pockets
well_d   = 4;      // extra depth at the left end: press there to lift the tool
well_len = 18;

fence_len = 25;    // guide walls beside the thin right end of flat tools
fence_t   = 2.2;

lid_t    = 3;
lid_lip  = 0.8;    // straight part of the lid edge, below the 45 degree slope
ledge    = 2;      // how far the lid reaches into the walls

click_h  = 0.8;    // height of the click bumps on the front wall
click_w  = 10;
click_y  = 2.8;

nut_label_w = 12;  // space for the name to the right of each nut driver

label_size  = 3.4;
label_depth = 0.6;
label_font  = "Liberation Sans Narrow:style=Bold";

e = 0.01;
$fn = 48;

// ---------------------------------------------------------------------------
// 4. CALCULATED LAYOUT
// ---------------------------------------------------------------------------

rows = len(bit_names);
cols = len(bit_names[0]);

nut     = [[nut_len, nut_d, nut_d, 0]];
adapter = [[adapter_len, adapter_w, adapter_w, 0]];

function seg_x(t, i) = i == 0 ? 0 : seg_x(t, i - 1) + t[i - 1][0];
function t_len(t)    = seg_x(t, len(t));
function t_h(t)      = max([for (s = t) s[2]]);
function t_lo(t)     = min([for (s = t) s[3] - s[1] / 2]);
function t_hi(t)     = max([for (s = t) s[3] + s[1] / 2]);
function p_len(t)    = t_len(t) + 2 * tool_clr;            // pocket length
function p_wid(t)    = t_hi(t) - t_lo(t) + 2 * tool_clr;   // pocket width

// Tool rows, front to back
tool_rows = [nut, nut, spudger, tweezers, black_driver, extension, silver_driver];

inner_w = max(concat([cols * bit_pitch_x, 3 * (p_len(nut) + nut_label_w)],
                     [for (t = tool_rows) p_len(t)]));

y_step = wall + bit_front + (rows - 1) * bit_pitch_y + bit_back;
function row_y(i) = i == 0 ? y_step + tool_gap
                           : row_y(i - 1) + p_wid(tool_rows[i - 1]) + tool_gap;
function axis_y(i) = row_y(i) + tool_clr - t_lo(tool_rows[i]);

y_back  = row_y(len(tool_rows)) - tool_gap;
outer_w = inner_w + 2 * wall;
outer_l = y_back + wall;

top_z   = floor_t + max(concat([bit_len], [for (t = tool_rows) t_h(t) + well_d]));
lid_z   = top_z + lid_gap;          // underside of the closed lid
outer_h = lid_z + lid_t;
deck_t  = top_z - proud;            // surface around the tools
deck_b  = floor_t + hole_depth;     // surface around the bits

lid_w = inner_w + 2 * ledge;
lid_l = y_back + ledge;

hex_af = bit_af + bit_clr;

// Every flat tool as [sections, x of left end, y of axis]
left  = -inner_w / 2 + tool_clr;
nut_step = inner_w / 3;
placed = concat(
    [for (r = [0, 1], k = [0:2]) [nut, left + k * nut_step, axis_y(r)]],
    [for (i = [2:len(tool_rows) - 1]) [tool_rows[i], left, axis_y(i)]],
    [[adapter, inner_w / 2 - tool_clr - adapter_len, axis_y(4)]]);

fenced_rows = [2, 3];   // spudger and tweezers

function axis_z(t) = top_z - t_h(t) / 2;

// ---------------------------------------------------------------------------
// 5. CHECKS
// ---------------------------------------------------------------------------

echo(outer_size = [outer_w, outer_l, outer_h]);
echo(unnamed_bits = len([for (r = bit_names, n = r) if (n == "?") 1]));

assert(max(outer_w, outer_l) <= bed, "Box does not fit the bed");
assert(min([for (r = bit_names) len(r)]) == cols && max([for (r = bit_names) len(r)]) == cols,
       "Every bit_names row needs the same number of names");
assert(bit_pitch_x - hex_af / cos(30) >= 1.2, "Walls between bit holes are too thin");
assert(bit_pitch_x > bit_head + 2, "Bit heads are too close together");
assert(wall - ledge - lid_clr >= 1.6, "Wall behind the lid groove is too thin");
assert(deck_t > deck_b, "Tool surface must be above the bit surface");
for (p = placed) {
    assert(t_h(p[0]) - proud >= lid_gap + lid_clr + 0.5,
           str("Pocket too shallow to hold the tool: ", p[0]));
    assert(axis_z(p[0]) - t_h(p[0]) / 2 >= floor_t, str("Pocket too deep: ", p[0]));
}
assert(fence_t < tool_gap, "Guide walls do not fit between the pockets");
assert(p_len(black_driver) + tool_gap + p_len(adapter) <= inner_w,
       "The adapter does not fit next to the black driver");

// ---------------------------------------------------------------------------
// 6. PARTS
// ---------------------------------------------------------------------------

module outline_2d(inset = 0) {
    r = corner_r - inset;
    hull()
        for (x = [-1, 1], y = [corner_r, outer_l - corner_r])
            translate([x * (outer_w / 2 - corner_r), y]) circle(r);
}

// Lid shape: straight lip, then 45 degree slopes on the sides and back.
// c = clearance and ext = extra length at the front, both used for the groove.
module lid_shape(w, l, c = 0, ext = 0) {
    s = lid_t - lid_lip;
    hull() {
        translate([-w / 2 - c, -ext, 0]) cube([w + 2 * c, l + c + ext, lid_lip]);
        translate([-w / 2 - c + s, -ext, lid_t - e]) cube([w + 2 * c - 2 * s, l + c + ext - s, e]);
    }
}

module groove(w, l, c) {
    s = lid_t - lid_lip;
    lid_shape(w, l, c, 1);
    translate([-w / 2 - c + s, -1, lid_t - 2 * e]) cube([w + 2 * c - 2 * s, l + c + 1 - s, 1]);
}

module tool_2d(t, c) {
    for (i = [0:len(t) - 1])
        translate([seg_x(t, i) - c, t[i][3] - t[i][1] / 2 - c])
            square([t[i][0] + 2 * c, t[i][1] + 2 * c]);
}

module pocket(t) {
    for (i = [0:len(t) - 1]) {
        z = axis_z(t) - t[i][2] / 2;
        translate([seg_x(t, i) - tool_clr, t[i][3] - t[i][1] / 2 - tool_clr, z])
            cube([t[i][0] + 2 * tool_clr, t[i][1] + 2 * tool_clr, lid_z - z]);
    }
    // press-down well at the left end
    z = axis_z(t) - t[0][2] / 2 - well_d;
    translate([-tool_clr, t[0][3] - t[0][1] / 2 - tool_clr, z])
        cube([min(well_len, t_len(t) / 4, t[0][0]) + tool_clr, t[0][1] + 2 * tool_clr, lid_z - z]);
}

module at_bits()
    for (r = [0:rows - 1], c = [0:cols - 1])
        translate([(c - (cols - 1) / 2) * bit_pitch_x,
                   wall + bit_front + (rows - 1 - r) * bit_pitch_y]) {
            $name = bit_names[r][c];
            children();
        }

module hex_2d(af) circle(d = af / cos(30), $fn = 6);

module label_2d(s) text(s, size = label_size, font = label_font, halign = "center", valign = "center");

// Ridge across x, with 45 degree faces
module ridge(w, h, extra = 0)
    translate([-w / 2, 0, 0]) rotate([90, 0, 90])
        linear_extrude(w) polygon([[-h - 0.4 - extra, 0], [-0.4 - extra, h], [0.4 + extra, h], [h + 0.4 + extra, 0]]);

// Walls up to the lid, so a thin tool end cannot leave its pocket upside down
module fences()
    for (i = fenced_rows) {
        t = tool_rows[i];
        w = t[len(t) - 1][1] / 2 + tool_clr;
        for (y = [-w - fence_t, w])
            translate([left + t_len(t) - fence_len, axis_y(i) + y, deck_t - e])
                cube([fence_len, fence_t, proud + e]);
    }

module body() {
    difference() {
        hull() {
            linear_extrude(e) outline_2d(0.6);
            translate([0, 0, 0.6]) linear_extrude(outer_h - 0.6) outline_2d();
        }
        // space above the bits and above the tools
        translate([-inner_w / 2, wall, deck_b]) cube([inner_w, y_step - wall, lid_z - deck_b + e]);
        translate([-inner_w / 2, y_step - e, deck_t]) cube([inner_w, y_back - y_step + e, lid_z - deck_t + e]);
        translate([0, 0, lid_z]) groove(lid_w, lid_l, lid_clr);

        for (p = placed) translate([p[1], p[2], 0]) pocket(p[0]);

        translate([0, 0, floor_t]) linear_extrude(hole_depth + 1) at_bits() hex_2d(hex_af);
        translate([0, 0, deck_b - 0.4]) linear_extrude(1) at_bits() hex_2d(hex_af + 0.8);
        translate([0, 0, deck_b - label_depth]) linear_extrude(1)
            at_bits() translate([0, -5.6]) label_2d($name);
        translate([0, 0, deck_t - label_depth]) linear_extrude(1)
            for (r = [0, 1], k = [0:2])
                translate([left - tool_clr + k * nut_step + (p_len(nut) + nut_step) / 2, axis_y(r)])
                    label_2d(nut_names[r][k]);
    }
    for (x = [-1, 1]) translate([x * inner_w / 4, click_y, lid_z - e]) ridge(click_w, click_h);
    fences();
}

module lid() {
    d = click_h + 0.2;
    ridge_back = click_y + click_h + 0.4 + 0.3 + 2;
    difference() {
        intersection() {
            lid_shape(lid_w, lid_l);
            linear_extrude(lid_t) outline_2d();
        }
        for (x = [-1, 1]) translate([x * inner_w / 4, 0, 0]) {
            // recess for the closed position
            translate([0, click_y, -e]) ridge(click_w + 1, d, 0.1);
            // channel, so the bump only touches the lid at the very end
            translate([-click_w / 2 - 0.5, ridge_back, -e]) cube([click_w + 1, lid_l, d + e]);
        }
        // thumb grip
        translate([0, 18, lid_t - 1.6]) linear_extrude(2)
            hull() for (x = [-1, 1]) translate([x * 12, 0]) circle(8);
    }
}

// ---------------------------------------------------------------------------
// 7. TEST PRINTS, PREVIEW AND COLLISION CHECK
// ---------------------------------------------------------------------------

module fit() {
    hex_tests = [0.2, 0.3, 0.4, 0.5, 0.6];
    lid_tests = [0.25, 0.35, 0.45];
    n = len(hex_tests);
    difference() {
        translate([0, 0, 0]) cube([n * bit_pitch_x, bit_pitch_y, hole_depth + 1]);
        for (i = [0:n - 1]) translate([(i + 0.5) * bit_pitch_x, 9, 0]) {
            translate([0, 0, 1]) linear_extrude(hole_depth + 1) hex_2d(bit_af + hex_tests[i]);
            translate([0, -5.6, hole_depth + 1 - label_depth]) linear_extrude(1) label_2d(str(hex_tests[i]));
        }
    }
    w = 26; l = 30; ow = w + 2 * (wall - ledge);
    for (i = [0:len(lid_tests) - 1])
        translate([ow / 2 + i * (ow + 4), bit_pitch_y + 6, 0]) difference() {
            translate([-ow / 2, 0, 0]) cube([ow, l + wall - ledge, 2 + lid_t]);
            translate([0, 0, 2]) groove(w, l, lid_tests[i]);
            translate([0, l / 2, 2 - label_depth]) linear_extrude(1) label_2d(str(lid_tests[i]));
        }
    translate([ow / 2 + len(lid_tests) * (ow + 4), bit_pitch_y + 6, 0]) lid_shape(w, l + 8);
}

module outline() {
    linear_extrude(2) difference() {
        translate([-inner_w / 2 - 2, y_step]) square([inner_w + 4, y_back - y_step + 2]);
        for (p = placed) translate([p[1], p[2]]) tool_2d(p[0], tool_clr);
    }
}

module dummies(boxy) {
    color("silver") translate([0, 0, floor_t]) {
        linear_extrude(bit_len) at_bits() hex_2d(bit_af);
        translate([0, 0, bit_len - 9]) linear_extrude(9) at_bits() circle(d = bit_head, $fn = 12);
    }
    color("dimgray") for (p = placed) translate([p[1], p[2], axis_z(p[0])])
        for (i = [0:len(p[0]) - 1]) {
            s = p[0][i];
            translate([seg_x(p[0], i), s[3], 0])
                if (boxy) translate([0, -s[1] / 2, -s[2] / 2]) cube([s[0], s[1], s[2]]);
                else scale([1, s[1], s[2]]) rotate([0, 90, 0]) cylinder(d = 1, h = s[0]);
        }
}

// Parts are lifted by 0.05 so that surfaces that only touch do not count.
module check() {
    intersection() { body(); translate([0, 0, 0.05]) dummies(true); }
    intersection() { body(); translate([0, 0, lid_z + 0.05]) lid(); }
    intersection() { translate([0, 0, lid_z]) lid(); dummies(true); }
}

lid_open = 70;     // how far the lid is pulled out in the assembly preview

if (part == "body") body();
else if (part == "lid") lid();
else if (part == "fit") fit();
else if (part == "outline") outline();
else if (part == "check") check();
else if (part == "assembly") {
    color("steelblue") body();
    dummies(false);
    color("orange", 0.6) translate([0, -lid_open, lid_z]) lid();
}
else assert(false, str("Unknown part: ", part));
