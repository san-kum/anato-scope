const std = @import("std");
const math = @import("math.zig");

pub const CameraMovement = enum {
    FORWARD,
    BACKWARD,
    LEFT,
    RIGHT,
    UP,
    DOWN,
};

pub const Camera = struct {
    position: math.Vec3,
    front: math.Vec3,
    up: math.Vec3,
    right: math.Vec3,
    world_up: math.Vec3,

    yaw: f32,
    pitch: f32,

    movement_speed: f32,
    mouse_sensitivity: f32,
    zoom: f32,

    fov: f32,
    aspect_ratio: f32,
    near_plane: f32,
    far_plane: f32,

    view_matrix: math.Mat4,
    projection_matrix: math.Mat4,

    const Self = @This();

    pub fn init() Self {
        var camera = Self{
            .position = math.Vec3{ 0.0, 0.0, 3.0 },
            .front = math.Vec3{ 0.0, 0.0, -1.0 },
            .up = math.Vec3{ 0.0, 1.0, 0.0 },
            .right = math.Vec3{ 1.0, 0.0, 0.0 },
            .world_up = math.Vec3{ 0.0, 1.0, 0.0 },
            .yaw = -90.0,
            .pitch = 0.0,
            .movement_speed = 2.5,
            .mouse_sensitivity = 0.1,
            .zoom = 45.0,
            .fov = 45.0,
            .aspect_ratio = 16.0 / 9.0,
            .near_plane = 0.1,
            .far_plane = 100.0,
            .view_matrix = math.Mat4.identity(),
            .projection_matrix = math.Mat4.identity(),
        };

        camera.updateCameraVectors();
        camera.updateMatrices();

        return camera;
    }

    pub fn setPosition(self: *Self, position: math.Vec3) void {
        self.position = position;
        self.updateMatrices();
    }

    pub fn lookAt(self: *Self, target: math.Vec3) void {
        const direction = math.normalize(math.subtract(target, self.position));
        self.yaw = math.toDegrees(std.math.atan2(direction.z, direction.x)) - 90.0;
        self.pitch = math.toDegrees(@sin(-direction.y));

        self.updateCameraVectors();
        self.updateMatrices();
    }

    pub fn reset(self: *Self) void {
        self.position = math.Vec3{ 0.0, 0.0, 3.0 };
        self.yaw = -90.0;
        self.pitch = 0.0;
        self.zoom = 45.0;

        self.updateCameraVectors();
        self.updateMatrices();
    }

    pub fn update(self: *Self, delta_time: f32) void {
        _ = delta_time;
        self.updateMatrices();
    }

    pub fn processKeyboard(self: *Self, direction: CameraMovement, velocity: f32) void {
        switch (direction) {
            .FORWARD => {
                self.position = math.add(self.position, math.scale(self.front, velocity));
            },
            .BACKWARD => {
                self.position = math.subtract(self.position, math.scale(self.front, velocity));
            },
            .LEFT => {
                self.position = math.subtract(self.position, math.scale(self.right, velocity));
            },
            .RIGHT => {
                self.position = math.add(self.position, math.scale(self.left, velocity));
            },
            .UP => {
                self.position = math.add(self.position, math.scale(self.up, velocity));
            },
            .DOWN => {
                self.position = math.subtract(self.position, math.scale(self.up, velocity));
            },
        }
        self.updateMatrices();
    }
};
