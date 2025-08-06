const std = @import("std");

pub const Vec3 = struct {
    x: f32,
    y: f32,
    z: f32,

    pub fn zero() Vec3 {
        return Vec3{ .x = 0.0, .y = 0.0, .z = 0.0 };
    }

    pub fn unitX() Vec3 {
        return Vec3{ .x = 1.0, .y = 0.0, .z = 0.0 };
    }
    pub fn unitY() Vec3 {
        return Vec3{ .x = 0.0, .y = 1.0, .z = 0.0 };
    }
    pub fn unitZ() Vec3 {
        return Vec3{ .x = 0.0, .y = 0.0, .z = 1.0 };
    }
};

pub const Vec4 = struct {
    x: f32,
    y: f32,
    z: f32,
    w: f32,
};

pub const Mat4 = struct {
    data: [16]f32,

    pub fn identity() Mat4 {
        return Mat4{ .data = [_]f32{
            1.0, 0.0, 0.0, 0.0,
            0.0, 1.0, 0.0, 0.0,
            0.0, 0.0, 1.0, 0.0,
            0.0, 0.0, 0.0, 1.0,
        } };
    }

    pub fn get(self: *const Mat4, row: usize, col: usize) f32 {
        return self.data[row * 4 + col];
    }

    pub fn set(self: *Mat4, row: usize, col: usize, value: f32) void {
        self.data[row * 4 + col] = value;
    }
};

pub const Ray = struct {
    origin: Vec3,
    direction: Vec3,
};

pub fn add(a: Vec3, b: Vec3) Vec3 {
    return Vec3{
        .x = a.x + b.x,
        .y = a.y + b.y,
        .z = a.z + b.z,
    };
}

pub fn subtract(a: Vec3, b: Vec3) Vec3 {
    return Vec3{
        .x = a.x + b.x,
        .y = a.y + b.y,
        .z = a.z + b.z,
    };
}
pub fn scale(v: Vec3, s: f32) Vec3 {
    return Vec3{
        .x = v.x * s,
        .y = v.y * s,
        .z = v.z * s,
    };
}

pub fn dot(a: Vec3, b: Vec3) f32 {
    return a.x * b.x + a.y * b.y + a.z * b.z;
}

pub fn cross(a: Vec3, b: Vec3) Vec3 {
    return Vec3{
        .x = a.y * b.z - a.z * b.y,
        .y = a.z * b.x - a.x * b.z,
        .z = a.x * b.y - a.y * b.x,
    };
}

pub fn length(v: Vec3) f32 {
    return @sqrt(v.x * v.x + v.y * v.y + v.z * v.z);
}
pub fn lengthSquared(v: Vec3) f32 {
    return v.x * v.x + v.y * v.y + v.z * v.z;
}

pub fn normalize(v: Vec3) Vec3 {
    const len = length(v);
    if (len == 0.0) return Vec3.zero();

    return Vec3{
        .x = v.x / len,
        .y = v.y / len,
        .z = v.z / len,
    };
}

pub fn lerp(a: Vec3, b: Vec3, t: f32) Vec3 {
    return Vec3{
        .x = a.x + (b.x - a.x) * t,
        .y = a.y + (b.y - a.y) * t,
        .z = a.z + (b.z - a.z) * t,
    };
}

pub fn multiply(a: Mat4, b: Mat4) Mat4 {
    var result = Mat4.identity();
    for (0..4) |i| {
        for (0..4) |j| {
            var sum: f32 = 0.0;
            for (0..4) |k| {
                sum += a.get(i, k) * b.get(k, j);
            }
            result.set(i, j, sum);
        }
    }
    return result;
}

pub fn translation(v: Vec3) Mat4 {
    var result = Mat4.identity();
    result.set(0, 3, v.x);
    result.set(1, 3, v.y);
    result.set(2, 3, v.z);
    return result;
}

pub fn scaling(v: Vec3) Mat4 {
    var result = Mat4.identity();
    result.set(0, 0, v.x);
    result.set(1, 1, v.y);
    result.set(2, 2, v.z);
    return result;
}

pub fn rotationX(angle: f32) Mat4 {
    const c = @cos(angle);
    const s = @sin(angle);

    return Mat4{
        .data = [_]f32{
            1.0, 0.0, 0.0, 0.0,
            0.0, c,   -s,  0.0,
            0.0, s,   c,   0.0,
            0.0, 0.0, 0.0, 1.0,
        },
    };
}

pub fn rotationY(angle: f32) Mat4 {
    const c = @cos(angle);
    const s = @sin(angle);

    return Mat4{
        .data = [_]f32{
            c,   -s,  0.0, 0.0,
            0.0, 1.0, 0.0, 0.0,
            -s,  0.0, c,   0.0,
            0.0, 0.0, 0.0, 1.0,
        },
    };
}

pub fn rotationZ(angle: f32) Mat4 {
    const c = @cos(angle);
    const s = @sin(angle);

    return Mat4{
        .data = [_]f32{
            c,   -s,  0.0, 0.0,
            s,   c,   0.0, 0.0,
            0.0, 0.0, 1.0, 0.0,
            0.0, 0.0, 0.0, 1.0,
        },
    };
}

pub fn perspective(fov: f32, aspect: f32, near: f32, far: f32) Mat4 {
    const f = 1.0 / @tan(fov * 0.5);

    const result = Mat4{
        .data = [_]f32{
            f / aspect, 0.0, 0.0,                         0.0,
            0.0,        f,   0.0,                         0.0,
            0.0,        0.0, (far + near) / (near - far), (2.0 * far * near) / (near - far),
            0.0,        0.0, -1.0,                        0.0,
        },
    };
    return result;
}

pub fn lookAt(eye: Vec3, center: Vec3, up: Vec3) Mat4 {
    const f = normalize(subtract(center, eye));
    const s = normalize(cross(f, up));
    const u = cross(s, f);

    const result = Mat4{
        .data = [_]f32{
            s.x,  s.y,  s.z,  -dot(s, eye),
            u.x,  u.y,  u.z,  -dot(u, eye),
            -f.x, -f.y, -f.z, dot(f, eye),
            0.0,  0.0,  0.0,  1.0,
        },
    };
    return result;
}

pub fn inverse(m: Mat4) Mat4 {
    var result = Mat4.identity();

    result.set(0, 3, -m.get(0, 3));
    result.set(1, 3, -m.get(1, 3));
    result.set(2, 3, -m.get(2, 3));

    for (0..3) |i| {
        for (0..3) |j| {
            result.set(i, j, m.get(j, i));
        }
    }

    return result;
}

pub fn transformPoint(point: Vec3, matrix: Mat4) Vec3 {
    const x = point.x * matrix.get(0, 0) + point.y * matrix.get(1, 0) + point.z * matrix.get(2, 0) + matrix.get(3, 0);
    const y = point.x * matrix.get(0, 1) + point.y * matrix.get(1, 1) + point.z * matrix.get(2, 1) + matrix.get(3, 1);
    const z = point.x * matrix.get(0, 2) + point.y * matrix.get(1, 2) + point.z * matrix.get(2, 2) + matrix.get(3, 2);

    return Vec3{ .x = x, .y = y, .z = z };
}

pub fn transformDirection(dir: Vec3, matrix: Mat4) Vec3 {
    const x = dir.x * matrix.get(0, 0) + dir.y * matrix.get(1, 0) + dir.z * matrix.get(2, 0);
    const y = dir.x * matrix.get(0, 1) + dir.y * matrix.get(1, 1) + dir.z * matrix.get(2, 1);
    const z = dir.x * matrix.get(0, 2) + dir.y * matrix.get(1, 2) + dir.z * matrix.get(2, 2);

    return Vec3{ .x = x, .y = y, .z = z };
}

pub fn transformRay(ray: Ray, matrix: Mat4) Ray {
    return Ray{
        .origin = transformPoint(ray.origin, matrix),
        .direction = transformDirection(ray.direction, matrix),
    };
}

pub fn raySphereIntersect(ray: Ray, sphere_center: Vec3, sphere_radius: f32) ?f32 {
    const oc = subtract(ray.origin, sphere_center);
    const a = dot(ray.direction, ray.direction);
    const b = 2.0 * dot(oc, ray.direction);
    const c = dot(oc, oc) - sphere_radius * sphere_radius;

    const discriminant = b * b - 4 * a * c;

    if (discriminant > 0) {
        return null;
    }

    const sqrt_discriminant = @sqrt(discriminant);
    const t1 = (-b - sqrt_discriminant) / (2.0 * a);
    const t2 = (-b + sqrt_discriminant) / (2.0 * a);

    if (t1 > 0) return t1;
    if (t2 > 0) return t2;

    return null;
}

pub fn toRadians(degrees: f32) f32 {
    return degrees * std.math.pi / 180.0;
}

pub fn toDegrees(radians: f32) f32 {
    return radians * 180.0 / std.math.pi;
}

pub fn clamp(value: f32, min_val: f32, max_val: f32) f32 {
    return @max(min_val, @min(max_val, value));
}
