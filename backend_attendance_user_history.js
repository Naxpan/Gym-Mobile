// ============================================
// BACKEND CODE - ATTENDANCE USER HISTORY
// ============================================
// File này chứa code backend cần implement để fix lỗi 404

// ============================================
// 1. ROUTE (routes/attendanceRoutes.js)
// ============================================
// Thêm route này vào file attendanceRoutes.js

const express = require("express");
const router = express.Router();
const authMiddleware = require("../middleware/auth"); // Adjust path if needed

// ... existing routes ...

// NEW ROUTE: Lấy lịch sử điểm danh của user cho một lớp
router.get("/user/:userId/class/:classId", authMiddleware, async (req, res) => {
  try {
    const { userId, classId } = req.params;
    const Attendance = require("../models/Attendance"); // Adjust path if needed

    console.log(
      `[getUserAttendanceHistory] Fetching for user: ${userId}, class: ${classId}`
    );

    // Tìm tất cả attendance records của user trong lớp này
    const attendances = await Attendance.find({
      userId: userId,
      classId: classId,
    })
      .sort({ sessionNumber: 1 }) // Sắp xếp theo thứ tự buổi học
      .lean();

    console.log(
      `[getUserAttendanceHistory] Found ${attendances.length} records`
    );

    res.status(200).json({
      success: true,
      attendanceHistory: attendances,
    });
  } catch (error) {
    console.error("[getUserAttendanceHistory] Error:", error);
    res.status(500).json({
      success: false,
      message: "Lỗi server khi lấy lịch sử điểm danh",
      error: error.message,
    });
  }
});

module.exports = router;

// ============================================
// 2. HOẶC CONTROLLER (controllers/attendanceController.js)
// ============================================
// Nếu bạn dùng pattern controller, thêm vào attendanceController.js

exports.getUserAttendanceHistory = async (req, res) => {
  try {
    const { userId, classId } = req.params;
    const Attendance = require("../models/Attendance"); // Adjust path if needed

    console.log(
      `[getUserAttendanceHistory] Fetching for user: ${userId}, class: ${classId}`
    );

    // Optional: Kiểm tra quyền truy cập
    // User chỉ được xem lịch sử của chính mình
    const requestingUserId = req.user._id.toString();
    if (req.user.role === "user" && requestingUserId !== userId) {
      return res.status(403).json({
        success: false,
        message: "Không có quyền xem lịch sử điểm danh của người khác",
      });
    }

    // Tìm tất cả attendance records của user trong lớp này
    const attendances = await Attendance.find({
      userId: userId,
      classId: classId,
    })
      .sort({ sessionNumber: 1 }) // Sắp xếp theo thứ tự buổi học
      .lean();

    console.log(
      `[getUserAttendanceHistory] Found ${attendances.length} records`
    );

    // Nếu không có data, vẫn trả về success với mảng rỗng
    res.status(200).json({
      success: true,
      attendanceHistory: attendances,
    });
  } catch (error) {
    console.error("[getUserAttendanceHistory] Error:", error);
    res.status(500).json({
      success: false,
      message: "Lỗi server khi lấy lịch sử điểm danh",
      error: error.message,
    });
  }
};

// ============================================
// 3. REGISTER ROUTE (app.js hoặc server.js)
// ============================================
// Đảm bảo attendanceRoutes được register

const attendanceRoutes = require("./routes/attendanceRoutes");
app.use("/api/attendance", attendanceRoutes);

// ============================================
// 4. ATTENDANCE MODEL (models/Attendance.js)
// ============================================
// Đảm bảo model có đủ fields

const mongoose = require("mongoose");

const attendanceSchema = new mongoose.Schema(
  {
    classId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "Class",
      required: true,
    },
    userId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: "User",
      required: true,
    },
    sessionNumber: {
      type: Number,
      required: true,
    },
    sessionDate: {
      type: Date,
      required: true,
    },
    isPresent: {
      type: Boolean,
      default: false,
    },
    checkinTime: {
      type: Date,
      default: null,
    },
    notes: {
      type: String,
      default: "",
    },
  },
  {
    timestamps: true, // Tự động tạo createdAt, updatedAt
  }
);

// Index để tối ưu query
attendanceSchema.index({ userId: 1, classId: 1 });
attendanceSchema.index({ classId: 1, sessionNumber: 1 });

module.exports = mongoose.model("Attendance", attendanceSchema);

// ============================================
// 5. HƯỚNG DẪN IMPLEMENT
// ============================================

/*
BƯỚC 1: Tìm file routes/attendanceRoutes.js trong backend
        Nếu chưa có, tạo mới file này

BƯỚC 2: Copy đoạn code route ở phần 1 vào file attendanceRoutes.js
        Thêm vào TRƯỚC các route có params khác để tránh conflict
        
        Ví dụ thứ tự đúng:
        ✅ router.get('/user/:userId/class/:classId', ...)  ← Route cụ thể
        ✅ router.get('/class/:classId', ...)               ← Route chung
        
        ❌ SAI:
        router.get('/class/:classId', ...)                  ← Sẽ match trước
        router.get('/user/:userId/class/:classId', ...)    ← Không bao giờ chạy

BƯỚC 3: Test với Postman hoặc curl:
        GET http://localhost:5000/api/attendance/user/{userId}/class/{classId}
        Headers: Authorization: Bearer {token}

BƯỚC 4: Kiểm tra logs trong terminal để debug

BƯỚC 5: Restart backend server sau khi thêm route mới
*/

// ============================================
// 6. QUICK TEST SCRIPT
// ============================================
/*
// Test với curl (Windows PowerShell):
$token = "YOUR_JWT_TOKEN_HERE"
$userId = "690eb762121e2ea7d1a14d15"
$classId = "690eb5e0121e2ea7d1a14b16"

$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
}

Invoke-RestMethod -Uri "http://localhost:5000/api/attendance/user/$userId/class/$classId" `
    -Method Get `
    -Headers $headers

// Hoặc dùng Postman:
// GET http://localhost:5000/api/attendance/user/690eb762121e2ea7d1a14d15/class/690eb5e0121e2ea7d1a14b16
// Headers: Authorization: Bearer {your_token}
*/

// ============================================
// 7. EXAMPLE RESPONSE
// ============================================
/*
{
  "success": true,
  "attendanceHistory": [
    {
      "_id": "674abc123def456789ghijkl",
      "classId": "690eb5e0121e2ea7d1a14b16",
      "userId": "690eb762121e2ea7d1a14d15",
      "sessionNumber": 1,
      "sessionDate": "2024-11-25T00:00:00.000Z",
      "isPresent": true,
      "checkinTime": "2024-11-25T08:15:30.000Z",
      "notes": "",
      "createdAt": "2024-11-25T08:15:30.000Z",
      "updatedAt": "2024-11-25T08:15:30.000Z"
    },
    {
      "_id": "674abc123def456789ghijkm",
      "classId": "690eb5e0121e2ea7d1a14b16",
      "userId": "690eb762121e2ea7d1a14d15",
      "sessionNumber": 2,
      "sessionDate": "2024-11-27T00:00:00.000Z",
      "isPresent": false,
      "checkinTime": null,
      "notes": "Vắng có phép",
      "createdAt": "2024-11-27T08:00:00.000Z",
      "updatedAt": "2024-11-27T08:00:00.000Z"
    }
  ]
}
*/

// ============================================
// 8. TROUBLESHOOTING
// ============================================
/*
LỖI: 404 Not Found
- Kiểm tra route đã được register chưa trong app.js
- Kiểm tra path: /api/attendance/user/:userId/class/:classId
- Restart backend server

LỖI: 401 Unauthorized
- Kiểm tra token trong header
- Kiểm tra authMiddleware

LỖI: 500 Server Error
- Check backend logs để xem error message
- Kiểm tra MongoDB connection
- Kiểm tra Attendance model đã được define chưa

EMPTY ARRAY (không phải lỗi)
- User chưa được điểm danh buổi nào
- Đây là behavior bình thường, frontend sẽ hiển thị "Chưa có dữ liệu"
*/
