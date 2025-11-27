x: f32,
y: f32 = 0,

const Pt = @This();

pub fn returnX(pt: Pt) f32 {
    return pt.x;
}
