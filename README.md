# Chuẩn hóa quy trình phục vụ bàn (Service Sequence) và tăng giá trị bill

> **Nhóm chuyên môn:** F&B, Nhà hàng, Khách sạn & Du lịch | **Kho độc lập:** `vbc-official/fnb-restaurant-service-sequence` | **Giấy phép:** MIT

Xây dựng quy trình phục vụ bàn chuẩn mực (Steps of Service) từ lúc đón khách đến khi tiễn khách, kết hợp kịch bản gợi ý món thông minh (Suggestive Selling & Upselling) để nâng cao trải nghiệm và tăng giá trị hóa đơn trung bình.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Chuẩn hóa quy trình phục vụ bàn (Service Sequence) và tăng giá trị bill** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Đào tạo nhân viên phục vụ mới (Onboarding) tại nhà hàng, quán ăn, bistro hoặc cafe phục vụ tại bàn.
- Khách hàng phàn nàn về việc nhân viên phục vụ thiếu đồng bộ, quên món, chậm tính tiền hoặc thái độ thiếu nhiệt tình.
- Muốn tăng giá trị hóa đơn trung bình (AOV / Average Check) thêm 10-20% thông qua kỹ năng bán hàng tự nhiên của đội ngũ phục vụ.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fnb-restaurant-service-sequence` để thực hiện: Chuẩn hóa quy trình phục vụ bàn (Service Sequence) và tăng giá trị bill."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Chuẩn hóa quy trình phục vụ bàn (Service Sequence) và tăng giá trị bill."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Chuẩn hóa quy trình phục vụ bàn (Service Sequence) và tăng giá trị bill."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Chuẩn mực phục vụ bàn quốc tế (Sequence of Service) trong ngành Nhà hàng - Khách sạn.
- Bộ chỉ số thời gian phục vụ chuẩn (Service Timing Standards) theo từng phân khúc nhà hàng.
- Kỹ thuật bán hàng gợi ý (Suggestive Selling, Upselling, Cross-selling) không gây phản cảm cho thực khách.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Mô hình & phân khúc nhà hàng** | Casual Dining, Fine Dining, Lẩu/Nướng, Quán nhậu hay Cafe bistro để xác định mức độ trang trọng. |
| **Thực đơn & món cần đẩy bán** | Danh sách các món chủ lực (Stars), món lãi cao (Puzzles), đồ uống kèm và món tráng miệng. |
| **Sơ đồ bàn & phân khu (Station)** | Số lượng bàn mỗi nhân viên phụ trách và quy trình hỗ trợ chéo giữa runner (người chạy món) và server (người chăm sóc bàn). |
| **Thời gian chuẩn chế biến** | Thời gian bếp/bar cần để ra món khai vị, món chính và đồ uống trong giờ bình thường và cao điểm. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Mô hình & phân khúc nhà hàng": "<Casual Dining, Fine Dining, Lẩu/Nướng, Quán nhậu>",
  "Thực đơn & món cần đẩy bán": "<Danh sách các món chủ lực (Stars), món lãi cao (>",
  "Sơ đồ bàn & phân khu (Station)": "<Số lượng bàn mỗi nhân viên phụ trách và quy trìn>",
  "Thời gian chuẩn chế biến": "<Thời gian bếp/bar cần để ra món khai vị, món chí>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Bước 1-3: Đón khách, xếp bàn và chào hỏi ban đầu
  - Đón khách tại cửa trong vòng 15 giây với nụ cười, kiểm tra thông tin đặt bàn hoặc số lượng khách (bao gồm ghế trẻ em nếu có).
  - Dẫn khách vào bàn, kéo ghế (nếu mô hình phù hợp), trao thực đơn đã mở sẵn trang đồ uống/món đặc trưng và rót nước lọc chào mừng trong vòng 2 phút.

### Bước 2: Bước 4-5: Tư vấn thực đơn, ghi order và kích hoạt Upsell tự nhiên
  - Áp dụng kỹ thuật Suggestive Selling: gợi ý cụ thể 1-2 món bán chạy hoặc combo phù hợp với số lượng khách, gợi ý đồ uống đi kèm và món thêm (topping/side dish).
  - Xác nhận lại toàn bộ order (Repeat Order), hỏi rõ yêu cầu dị ứng thực phẩm hoặc mức độ cay/chín, sau đó nhập POS ngay lập tức.

### Bước 3: Bước 6-7: Phục vụ đồ uống, lên món và kiểm tra hài lòng (2-Minute Check)
  - Phục vụ đồ uống trước (trong 5 phút), khai vị (trong 10-12 phút) và món chính (trong 18-25 phút) theo đúng quy tắc ưu tiên phụ nữ, trẻ em, người lớn tuổi.
  - Quay lại bàn kiểm tra sự hài lòng sau khi khách ăn được 2 miếng hoặc 2 phút (2-Minute Check) để xử lý kịp thời nếu món chưa vừa miệng.

### Bước 4: Bước 8-9: Dọn bàn, gợi ý tráng miệng và thanh toán nhanh
  - Thu dọn đĩa bẩn khi cả bàn đã dùng xong (tránh dọn khi người khác vẫn đang ăn ở mô hình trang trọng), lau sạch bàn và gợi ý món tráng miệng/cà phê.
  - Khi khách yêu cầu thanh toán, mang hóa đơn kiểm tra lại cẩn thận trong vòng 2-3 phút, hỗ trợ đa dạng phương thức thanh toán và hoàn tiền thừa ngay.

### Bước 5: Bước 10: Tiễn khách, xin đánh giá và dọn bàn (Table Turnaround)
  - Cảm ơn khách bằng ánh mắt thân thiện, nhắc khách kiểm tra tư trang cá nhân và mời đặt thẻ tích điểm/đánh giá QR nếu hài lòng.
  - Dọn dẹp và setup lại bàn sạch sẽ sẵn sàng đón khách mới trong vòng 3-5 phút.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Quy tắc 15 giây - 2 phút - 5 phút: Chào đón trong 15 giây, tiếp cận bàn trong 2 phút, ra đồ uống trong 5 phút.
- Giá trị hóa đơn trung bình (Average Check) = Tổng doanh thu / Tổng số khách (PPA) hoặc Tổng số hóa đơn (AOV).
- Quy tắc kiểm tra hài lòng: Hỏi câu mở hoặc cụ thể ('Dạ món bò sốt tiêu hôm nay độ chín đã vừa ý anh/chị chưa ạ?') thay vì hỏi chung chung khi khách đang nhai.

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Nhân viên đứng tụ tập nói chuyện riêng ở góc quán trong khi khách phải giơ tay gọi nhiều lần để xin thêm nước hoặc tính tiền.
- [!] Bán hàng kiểu ép buộc (Hard-sell) khiến khách khó chịu thay vì gợi ý dựa trên nhu cầu thực tế của bàn khách.
- [!] Quên kiểm tra thông tin dị ứng thực phẩm hoặc không báo trước cho khách khi thời gian chờ món giờ cao điểm kéo dài hơn 25 phút.

### Checklist đầu ra bắt buộc
- [ ] Tài liệu SOP Quy trình phục vụ bàn 10 bước chuẩn hóa kèm tiêu chuẩn thời gian (Service Timing).
- [ ] Bộ kịch bản câu thoại gợi ý món (Upsell Scripts) cho từng tình huống (khách đi 2 người, gia đình, tiếp khách).
- [ ] Thẻ kiểm tra chất lượng phục vụ (Service Observation Checklist) dành cho Quản lý ca.
- [ ] KPI đánh giá nhân viên phục vụ (tốc độ ra bill, điểm hài lòng, doanh thu món đẩy bán).

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fnb-restaurant-service-sequence.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fnb-restaurant-service-sequence` (Windows) hoặc `~/.gemini/config/plugins/fnb-restaurant-service-sequence` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fnb-restaurant-service-sequence/` vào `.agents/skills/fnb-restaurant-service-sequence` hoặc `.claude/skills/fnb-restaurant-service-sequence`.

### Cấu trúc tệp trong Repository
```text
fnb-restaurant-service-sequence/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fnb-restaurant-service-sequence/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
