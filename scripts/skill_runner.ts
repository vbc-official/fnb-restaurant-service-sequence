import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
