// ========================================
// BACKEND EXAMPLE: Xác nhận thanh toán Membership với Notification
// ========================================
// File này chứa code mẫu để thêm vào backend của bạn

const express = require("express");
const router = express.Router();
const Membership = require("../models/Membership");
const User = require("../models/User");
const Notification = require("../models/Notification");
const authMiddleware = require("../middleware/auth");
const adminMiddleware = require("../middleware/admin");

// ========================================
// HELPER FUNCTION: Format Date
// ========================================
function formatDate(date) {
  return new Intl.DateTimeFormat("vi-VN", {
    day: "2-digit",
    month: "2-digit",
    year: "numeric",
  }).format(new Date(date));
}

// ========================================
// OPTION 1: XÁC NHẬN TRỰC TIẾP QUA MEMBERSHIP
// ========================================
// Route: PUT /api/memberships/:id/confirm
router.put(
  "/memberships/:id/confirm",
  authMiddleware,
  adminMiddleware,
  async (req, res) => {
    try {
      const membershipId = req.params.id;
      const adminId = req.user._id; // Admin đang xác nhận

      console.log("🔍 Confirming membership:", membershipId);

      // 1. Tìm membership
      const membership = await Membership.findById(membershipId);
      if (!membership) {
        return res.status(404).json({
          success: false,
          message: "Không tìm thấy membership",
        });
      }

      // 2. Cập nhật membership status
      membership.paymentStatus = true;
      membership.status = "active";

      // 3. Set startDate và endDate nếu chưa có
      if (!membership.startDate) {
        membership.startDate = new Date();
      }
      if (!membership.endDate) {
        // Tính endDate dựa trên duration
        const duration = membership.duration || 30; // mặc định 30 ngày
        membership.endDate = new Date(membership.startDate);
        membership.endDate.setDate(membership.endDate.getDate() + duration);
      }

      await membership.save();

      // 4. Cập nhật user's membership reference
      await User.findByIdAndUpdate(membership.user, {
        membership: membership._id,
      });

      // ========================================
      // ✅✅✅ 5. TẠO NOTIFICATION CHO USER ✅✅✅
      // ========================================
      await Notification.create({
        recipient: membership.user, // User ID
        title: "Thanh toán thẻ thành viên thành công",
        message: `Thanh toán cho gói '${
          membership.type
        }' đã được xác nhận. Thẻ thành viên của bạn đã được kích hoạt từ ${formatDate(
          membership.startDate
        )} đến ${formatDate(membership.endDate)}.`,
        type: "membership-payment-confirmed",
        relatedId: membership._id,
        sender: adminId,
        isRead: false,
      });

      console.log(
        "✅ Membership payment confirmed and notification sent to user:",
        membership.user
      );

      // 6. Response
      res.json({
        success: true,
        message: "Xác nhận thanh toán membership thành công",
        membership: membership,
      });
    } catch (error) {
      console.error("❌ Error confirming membership payment:", error);
      res.status(500).json({
        success: false,
        message: "Lỗi khi xác nhận thanh toán membership",
        error: error.message,
      });
    }
  }
);

// ========================================
// OPTION 2: XÁC NHẬN QUA PAYMENT MODEL
// ========================================
// Route: PUT /api/payments/:id/confirm
router.put(
  "/payments/:id/confirm",
  authMiddleware,
  adminMiddleware,
  async (req, res) => {
    try {
      const paymentId = req.params.id;
      const adminId = req.user._id;

      console.log("🔍 Confirming payment:", paymentId);

      const payment = await Payment.findById(paymentId);
      if (!payment) {
        return res.status(404).json({
          success: false,
          message: "Không tìm thấy payment",
        });
      }

      // Kiểm tra loại payment
      if (payment.paymentType === "membership") {
        // Cập nhật membership
        const membership = await Membership.findById(payment.membershipId);
        if (membership) {
          membership.paymentStatus = true;
          membership.status = "active";

          // Set dates nếu chưa có
          if (!membership.startDate) {
            membership.startDate = new Date();
          }
          if (!membership.endDate) {
            const duration = membership.duration || 30;
            membership.endDate = new Date(membership.startDate);
            membership.endDate.setDate(membership.endDate.getDate() + duration);
          }

          await membership.save();

          // Update user reference
          await User.findByIdAndUpdate(membership.user, {
            membership: membership._id,
          });

          // ========================================
          // ✅ TẠO NOTIFICATION CHO MEMBERSHIP PAYMENT
          // ========================================
          await Notification.create({
            recipient: membership.user,
            title: "Thanh toán thẻ thành viên thành công",
            message: `Thanh toán cho gói '${
              membership.type
            }' đã được xác nhận. Thẻ thành viên của bạn đã được kích hoạt từ ${formatDate(
              membership.startDate
            )} đến ${formatDate(membership.endDate)}.`,
            type: "membership-payment-confirmed",
            relatedId: membership._id,
            sender: adminId,
            isRead: false,
          });

          console.log("✅ Notification sent for membership payment");
        }
      }

      // Nếu là class payment
      else if (payment.paymentType === "class") {
        const enrollment = await ClassEnrollment.findById(payment.enrollmentId);
        if (enrollment) {
          enrollment.paymentStatus = true;
          enrollment.status = "active";
          await enrollment.save();

          const classInfo = await Class.findById(enrollment.classId);

          // ========================================
          // ✅ TẠO NOTIFICATION CHO CLASS PAYMENT
          // ========================================
          await Notification.create({
            recipient: enrollment.userId,
            title: "Thanh toán lớp học thành công",
            message: `Thanh toán cho lớp '${classInfo.className}' đã được xác nhận. Bạn có thể bắt đầu tham gia lớp học.`,
            type: "class-payment-confirmed",
            relatedId: classInfo._id,
            sender: adminId,
            isRead: false,
          });

          console.log("✅ Notification sent for class payment");
        }
      }

      // Cập nhật payment status
      payment.status = "completed";
      payment.paymentStatus = true;
      await payment.save();

      res.json({
        success: true,
        message: "Xác nhận thanh toán thành công",
        payment: payment,
      });
    } catch (error) {
      console.error("❌ Error confirming payment:", error);
      res.status(500).json({
        success: false,
        message: "Lỗi khi xác nhận thanh toán",
        error: error.message,
      });
    }
  }
);

// ========================================
// OPTION 3: XÁC NHẬN TỪ CART CHECKOUT
// ========================================
// Route: POST /api/cart/checkout/confirm/:cartId
router.post(
  "/cart/checkout/confirm/:cartId",
  authMiddleware,
  adminMiddleware,
  async (req, res) => {
    try {
      const cartId = req.params.cartId;
      const adminId = req.user._id;

      console.log("🔍 Confirming cart checkout:", cartId);

      const cart = await Cart.findById(cartId).populate("items");
      if (!cart) {
        return res.status(404).json({
          success: false,
          message: "Không tìm thấy giỏ hàng",
        });
      }

      const notifications = []; // Lưu các notification đã tạo

      // Xử lý từng item trong cart
      for (const item of cart.items) {
        // ========================================
        // XỬ LÝ MEMBERSHIP ITEM
        // ========================================
        if (item.itemType === "membership") {
          let membership = await Membership.findById(item.itemId);

          if (!membership) {
            // Tạo membership mới từ cart item
            membership = await Membership.create({
              user: cart.user,
              type: item.name,
              price: item.price,
              duration: item.duration || 30,
              startDate: new Date(),
              status: "active",
              paymentStatus: true,
            });

            membership.endDate = new Date(membership.startDate);
            membership.endDate.setDate(
              membership.endDate.getDate() + membership.duration
            );
            await membership.save();
          } else {
            // Cập nhật membership đã có
            membership.paymentStatus = true;
            membership.status = "active";
            if (!membership.startDate) {
              membership.startDate = new Date();
            }
            if (!membership.endDate) {
              membership.endDate = new Date(membership.startDate);
              membership.endDate.setDate(
                membership.endDate.getDate() + (membership.duration || 30)
              );
            }
            await membership.save();
          }

          // Update user reference
          await User.findByIdAndUpdate(cart.user, {
            membership: membership._id,
          });

          // ✅ TẠO NOTIFICATION CHO MEMBERSHIP
          const notification = await Notification.create({
            recipient: cart.user,
            title: "Thanh toán thẻ thành viên thành công",
            message: `Thanh toán cho gói '${
              membership.type
            }' đã được xác nhận. Thẻ thành viên của bạn đã được kích hoạt từ ${formatDate(
              membership.startDate
            )} đến ${formatDate(membership.endDate)}.`,
            type: "membership-payment-confirmed",
            relatedId: membership._id,
            sender: adminId,
            isRead: false,
          });

          notifications.push(notification);
          console.log("✅ Notification sent for membership:", membership._id);
        }

        // ========================================
        // XỬ LÝ CLASS ITEM
        // ========================================
        else if (item.itemType === "class") {
          const enrollment = await ClassEnrollment.findOne({
            user: cart.user,
            classId: item.itemId,
          });

          if (enrollment) {
            enrollment.paymentStatus = true;
            enrollment.status = "active";
            await enrollment.save();

            const classInfo = await Class.findById(item.itemId);

            // ✅ TẠO NOTIFICATION CHO CLASS
            const notification = await Notification.create({
              recipient: cart.user,
              title: "Thanh toán lớp học thành công",
              message: `Thanh toán cho lớp '${classInfo.className}' đã được xác nhận. Bạn có thể bắt đầu tham gia lớp học.`,
              type: "class-payment-confirmed",
              relatedId: classInfo._id,
              sender: adminId,
              isRead: false,
            });

            notifications.push(notification);
            console.log("✅ Notification sent for class:", classInfo._id);
          }
        }
      }

      // Cập nhật cart status
      cart.status = "completed";
      await cart.save();

      console.log(
        `✅ Cart confirmed. Created ${notifications.length} notifications`
      );

      res.json({
        success: true,
        message: "Xác nhận giỏ hàng thành công",
        notificationsSent: notifications.length,
      });
    } catch (error) {
      console.error("❌ Error confirming cart:", error);
      res.status(500).json({
        success: false,
        message: "Lỗi khi xác nhận giỏ hàng",
        error: error.message,
      });
    }
  }
);

// ========================================
// OPTION 4: TỪ CHỐI THANH TOÁN
// ========================================
// Route: PUT /api/payments/:id/reject
router.put(
  "/payments/:id/reject",
  authMiddleware,
  adminMiddleware,
  async (req, res) => {
    try {
      const paymentId = req.params.id;
      const adminId = req.user._id;
      const { rejectionReason } = req.body;

      console.log("🔍 Rejecting payment:", paymentId);

      const payment = await Payment.findById(paymentId);
      if (!payment) {
        return res.status(404).json({
          success: false,
          message: "Không tìm thấy payment",
        });
      }

      // Cập nhật payment status
      payment.status = "rejected";
      payment.rejectionReason = rejectionReason || "Không đạt yêu cầu";
      await payment.save();

      // ========================================
      // ✅ TẠO NOTIFICATION TỪ CHỐI THANH TOÁN
      // ========================================
      await Notification.create({
        recipient: payment.userId,
        title: "Thanh toán bị từ chối",
        message: `Thanh toán của bạn không được chấp nhận. Lý do: ${payment.rejectionReason}. Vui lòng liên hệ admin để biết thêm chi tiết.`,
        type: "payment-rejected",
        relatedId: payment._id,
        sender: adminId,
        isRead: false,
      });

      console.log("✅ Payment rejected and notification sent");

      res.json({
        success: true,
        message: "Đã từ chối thanh toán",
        payment: payment,
      });
    } catch (error) {
      console.error("❌ Error rejecting payment:", error);
      res.status(500).json({
        success: false,
        message: "Lỗi khi từ chối thanh toán",
        error: error.message,
      });
    }
  }
);

module.exports = router;

// ========================================
// HƯỚNG DẪN SỬ DỤNG
// ========================================
/*

1. Copy code trên vào file route phù hợp của bạn:
   - backend/routes/membershipRoutes.js
   - backend/routes/paymentRoutes.js
   - backend/routes/cartRoutes.js

2. Import các model cần thiết ở đầu file:
   const Membership = require('../models/Membership');
   const User = require('../models/User');
   const Notification = require('../models/Notification');
   const Payment = require('../models/Payment');
   const Cart = require('../models/Cart');
   const Class = require('../models/Class');
   const ClassEnrollment = require('../models/ClassEnrollment');

3. Import middleware:
   const authMiddleware = require('../middleware/auth');
   const adminMiddleware = require('../middleware/admin');

4. Đăng ký routes trong app.js:
   const membershipRoutes = require('./routes/membershipRoutes');
   app.use('/api', membershipRoutes);

5. Test:
   - Admin xác nhận membership trong admin panel
   - Kiểm tra notification trong database
   - User mở app → Thấy thông báo với icon 💳

*/
