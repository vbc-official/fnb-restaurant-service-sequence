#!/usr/bin/env python3
"""Python runner and input validator for fnb-restaurant-service-sequence."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "310",
  "slug": "fnb-restaurant-service-sequence",
  "title": "Chuẩn hóa quy trình phục vụ bàn (Service Sequence) và tăng giá trị bill",
  "description": "Xây dựng quy trình phục vụ bàn chuẩn mực (Steps of Service) từ lúc đón khách đến khi tiễn khách, kết hợp kịch bản gợi ý món thông minh (Suggestive Selling & Upselling) để nâng cao trải nghiệm và tăng giá trị hóa đơn trung bình.",
  "category": "F&B, Nhà hàng, Khách sạn & Du lịch",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Mô hình & phân khúc nhà hàng",
      "detail": "Casual Dining, Fine Dining, Lẩu/Nướng, Quán nhậu hay Cafe bistro để xác định mức độ trang trọng."
    },
    {
      "field": "Thực đơn & món cần đẩy bán",
      "detail": "Danh sách các món chủ lực (Stars), món lãi cao (Puzzles), đồ uống kèm và món tráng miệng."
    },
    {
      "field": "Sơ đồ bàn & phân khu (Station)",
      "detail": "Số lượng bàn mỗi nhân viên phụ trách và quy trình hỗ trợ chéo giữa runner (người chạy món) và server (người chăm sóc bàn)."
    },
    {
      "field": "Thời gian chuẩn chế biến",
      "detail": "Thời gian bếp/bar cần để ra món khai vị, món chính và đồ uống trong giờ bình thường và cao điểm."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Bước 1-3: Đón khách, xếp bàn và chào hỏi ban đầu",
      "actions": [
        "Đón khách tại cửa trong vòng 15 giây với nụ cười, kiểm tra thông tin đặt bàn hoặc số lượng khách (bao gồm ghế trẻ em nếu có).",
        "Dẫn khách vào bàn, kéo ghế (nếu mô hình phù hợp), trao thực đơn đã mở sẵn trang đồ uống/món đặc trưng và rót nước lọc chào mừng trong vòng 2 phút."
      ]
    },
    {
      "stepTitle": "Bước 4-5: Tư vấn thực đơn, ghi order và kích hoạt Upsell tự nhiên",
      "actions": [
        "Áp dụng kỹ thuật Suggestive Selling: gợi ý cụ thể 1-2 món bán chạy hoặc combo phù hợp với số lượng khách, gợi ý đồ uống đi kèm và món thêm (topping/side dish).",
        "Xác nhận lại toàn bộ order (Repeat Order), hỏi rõ yêu cầu dị ứng thực phẩm hoặc mức độ cay/chín, sau đó nhập POS ngay lập tức."
      ]
    },
    {
      "stepTitle": "Bước 6-7: Phục vụ đồ uống, lên món và kiểm tra hài lòng (2-Minute Check)",
      "actions": [
        "Phục vụ đồ uống trước (trong 5 phút), khai vị (trong 10-12 phút) và món chính (trong 18-25 phút) theo đúng quy tắc ưu tiên phụ nữ, trẻ em, người lớn tuổi.",
        "Quay lại bàn kiểm tra sự hài lòng sau khi khách ăn được 2 miếng hoặc 2 phút (2-Minute Check) để xử lý kịp thời nếu món chưa vừa miệng."
      ]
    },
    {
      "stepTitle": "Bước 8-9: Dọn bàn, gợi ý tráng miệng và thanh toán nhanh",
      "actions": [
        "Thu dọn đĩa bẩn khi cả bàn đã dùng xong (tránh dọn khi người khác vẫn đang ăn ở mô hình trang trọng), lau sạch bàn và gợi ý món tráng miệng/cà phê.",
        "Khi khách yêu cầu thanh toán, mang hóa đơn kiểm tra lại cẩn thận trong vòng 2-3 phút, hỗ trợ đa dạng phương thức thanh toán và hoàn tiền thừa ngay."
      ]
    },
    {
      "stepTitle": "Bước 10: Tiễn khách, xin đánh giá và dọn bàn (Table Turnaround)",
      "actions": [
        "Cảm ơn khách bằng ánh mắt thân thiện, nhắc khách kiểm tra tư trang cá nhân và mời đặt thẻ tích điểm/đánh giá QR nếu hài lòng.",
        "Dọn dẹp và setup lại bàn sạch sẽ sẵn sàng đón khách mới trong vòng 3-5 phút."
      ]
    }
  ],
  "rules": [
    "Quy tắc 15 giây - 2 phút - 5 phút: Chào đón trong 15 giây, tiếp cận bàn trong 2 phút, ra đồ uống trong 5 phút.",
    "Giá trị hóa đơn trung bình (Average Check) = Tổng doanh thu / Tổng số khách (PPA) hoặc Tổng số hóa đơn (AOV).",
    "Quy tắc kiểm tra hài lòng: Hỏi câu mở hoặc cụ thể ('Dạ món bò sốt tiêu hôm nay độ chín đã vừa ý anh/chị chưa ạ?') thay vì hỏi chung chung khi khách đang nhai."
  ],
  "pitfalls": [
    "Nhân viên đứng tụ tập nói chuyện riêng ở góc quán trong khi khách phải giơ tay gọi nhiều lần để xin thêm nước hoặc tính tiền.",
    "Bán hàng kiểu ép buộc (Hard-sell) khiến khách khó chịu thay vì gợi ý dựa trên nhu cầu thực tế của bàn khách.",
    "Quên kiểm tra thông tin dị ứng thực phẩm hoặc không báo trước cho khách khi thời gian chờ món giờ cao điểm kéo dài hơn 25 phút."
  ],
  "checklist": [
    "Tài liệu SOP Quy trình phục vụ bàn 10 bước chuẩn hóa kèm tiêu chuẩn thời gian (Service Timing).",
    "Bộ kịch bản câu thoại gợi ý món (Upsell Scripts) cho từng tình huống (khách đi 2 người, gia đình, tiếp khách).",
    "Thẻ kiểm tra chất lượng phục vụ (Service Observation Checklist) dành cho Quản lý ca.",
    "KPI đánh giá nhân viên phục vụ (tốc độ ra bill, điểm hài lòng, doanh thu món đẩy bán)."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
