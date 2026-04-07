// ========================================
// BACKEND IMPLEMENTATION: USER-SPECIFIC ENDPOINTS
// ========================================
// Để fix lỗi 403 "Chỉ admin mới có quyền này" khi user truy cập membership

// 1. MEMBERSHIP USER ENDPOINT
// File: routes/membershipRoutes.js
// Thêm route này:

router.get("/user/:userId", authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const requestingUser = req.user;

    // Authorization: User chỉ được xem membership của chính mình
    if (
      requestingUser.role === "user" &&
      requestingUser._id.toString() !== userId
    ) {
      return res.status(403).json({
        success: false,
        message: "Bạn chỉ có thể xem membership của chính mình",
      });
    }

    console.log(`[getUserMembership] Fetching membership for user: ${userId}`);

    // Tìm membership của user
    const membership = await Membership.findOne({
      user: userId,
    }).populate("user", "username email fullName");

    if (!membership) {
      return res.status(404).json({
        success: false,
        message: "Người dùng chưa có gói thành viên nào",
      });
    }

    console.log(`✅ Found membership: ${membership._id}`);

    res.status(200).json({
      success: true,
      membership: membership,
    });
  } catch (error) {
    console.error("Error fetching user membership:", error);
    res.status(500).json({
      success: false,
      message: "Lỗi server khi lấy thông tin membership",
      error: error.message,
    });
  }
});

// 2. ATTENDANCE USER REPORT ENDPOINT
// File: routes/attendanceRoutes.js
// Thêm route này:

router.get("/user/:userId/report", authMiddleware, async (req, res) => {
  try {
    const { userId } = req.params;
    const requestingUser = req.user;

    // Authorization: User chỉ được xem report của chính mình
    if (
      requestingUser.role === "user" &&
      requestingUser._id.toString() !== userId
    ) {
      return res.status(403).json({
        success: false,
        message: "Bạn chỉ có thể xem báo cáo điểm danh của chính mình",
      });
    }

    console.log(
      `[getUserAttendanceReport] Generating report for user: ${userId}`
    );

    // Aggregate attendance data
    const attendanceStats = await Attendance.aggregate([
      { $match: { userId: mongoose.Types.ObjectId(userId) } },
      {
        $group: {
          _id: "$classId",
          totalSessions: { $sum: 1 },
          presentSessions: { $sum: { $cond: ["$isPresent", 1, 0] } },
          absentSessions: { $sum: { $cond: ["$isPresent", 0, 1] } },
          attendanceRate: {
            $avg: { $cond: ["$isPresent", 1, 0] },
          },
        },
      },
      {
        $lookup: {
          from: "classes",
          localField: "_id",
          foreignField: "_id",
          as: "class",
        },
      },
      { $unwind: "$class" },
    ]);

    // Calculate overall stats
    const overallStats = {
      totalClasses: attendanceStats.length,
      totalSessions: attendanceStats.reduce(
        (sum, stat) => sum + stat.totalSessions,
        0
      ),
      totalPresent: attendanceStats.reduce(
        (sum, stat) => sum + stat.presentSessions,
        0
      ),
      totalAbsent: attendanceStats.reduce(
        (sum, stat) => sum + stat.absentSessions,
        0
      ),
      overallAttendanceRate: 0,
    };

    if (overallStats.totalSessions > 0) {
      overallStats.overallAttendanceRate =
        (overallStats.totalPresent / overallStats.totalSessions) * 100;
    }

    const report = {
      userId: userId,
      generatedAt: new Date(),
      overallStats: overallStats,
      classSummary: attendanceStats.map((stat) => ({
        classId: stat._id,
        className: stat.class.className,
        serviceName: stat.class.serviceName,
        totalSessions: stat.totalSessions,
        presentSessions: stat.presentSessions,
        absentSessions: stat.absentSessions,
        attendanceRate: Math.round(stat.attendanceRate * 100 * 100) / 100, // Round to 2 decimals
      })),
    };

    console.log(
      `✅ Generated report for user ${userId}: ${overallStats.totalSessions} total sessions`
    );

    res.status(200).json({
      success: true,
      report: report,
    });
  } catch (error) {
    console.error("Error generating user attendance report:", error);
    res.status(500).json({
      success: false,
      message: "Lỗi server khi tạo báo cáo điểm danh",
      error: error.message,
    });
  }
});

// ========================================
// REGISTRATION TRONG APP.JS
// ========================================

// File: app.js
// Đảm bảo các route được register:

app.use("/api/memberships", membershipRoutes);
app.use("/api/attendance", attendanceRoutes);

// ========================================
// MIDDLEWARE AUTH PERMISSION
// ========================================

// File: middleware/auth.js
// Thêm helper function để check permission:

const checkUserPermission = (req, res, next) => {
  const requestingUserId = req.user._id.toString();
  const targetUserId = req.params.userId;

  // Admin có thể truy cập tất cả
  if (req.user.role === "admin") {
    return next();
  }

  // User chỉ được truy cập data của chính mình
  if (req.user.role === "user" && requestingUserId !== targetUserId) {
    return res.status(403).json({
      success: false,
      message: "Bạn không có quyền truy cập dữ liệu này",
    });
  }

  // Trainer có thể được xử lý riêng nếu cần
  next();
};

// Sử dụng:
// router.get('/user/:userId', authMiddleware, checkUserPermission, controller);

// ========================================
// TEST ENDPOINTS
// ========================================

// Test membership endpoint:
// GET http://localhost:5000/api/memberships/user/692c2bc633fae80f15817343
// Headers: Authorization: Bearer {token}

// Test attendance report endpoint:
// GET http://localhost:5000/api/attendance/user/692c2bc633fae80f15817343/report
// Headers: Authorization: Bearer {token}

// Expected responses:
// 200: Success with data
// 404: No membership/attendance found (normal for new users)
// 403: Permission denied
// 401: Invalid token

// ========================================
// FLUTTER INTEGRATION
// ========================================

// Sau khi implement backend, Flutter app sẽ:
// 1. Không còn bị lỗi 403 khi load membership
// 2. Có thể xem báo cáo điểm danh chi tiết
// 3. User chỉ thấy data của chính mình
// 4. Hiệu suất tốt hơn vì không query toàn bộ database

console.log("✅ Backend endpoints implemented successfully!");
