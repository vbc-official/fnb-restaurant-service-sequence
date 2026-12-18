#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="310"
SKILL_SLUG="fnb-restaurant-service-sequence"
REPO_URL="https://github.com/vbc-official/fnb-restaurant-service-sequence.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Mô hình & phân khúc nhà hàng" "Casual Dining, Fine Dining, Lẩu/Nướng, Quán nhậu hay Cafe bistro để xác định mức độ trang trọng."
  printf '  - %s: %s\n' "Thực đơn & món cần đẩy bán" "Danh sách các món chủ lực (Stars), món lãi cao (Puzzles), đồ uống kèm và món tráng miệng."
  printf '  - %s: %s\n' "Sơ đồ bàn & phân khu (Station)" "Số lượng bàn mỗi nhân viên phụ trách và quy trình hỗ trợ chéo giữa runner (người chạy món) và server (người chăm sóc bàn)."
  printf '  - %s: %s\n' "Thời gian chuẩn chế biến" "Thời gian bếp/bar cần để ra món khai vị, món chính và đồ uống trong giờ bình thường và cao điểm."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Tài liệu SOP Quy trình phục vụ bàn 10 bước chuẩn hóa kèm tiêu chuẩn thời gian (Service Timing)."
  printf '%s\n' "2. [ ] Bộ kịch bản câu thoại gợi ý món (Upsell Scripts) cho từng tình huống (khách đi 2 người, gia đình, tiếp khách)."
  printf '%s\n' "3. [ ] Thẻ kiểm tra chất lượng phục vụ (Service Observation Checklist) dành cho Quản lý ca."
  printf '%s\n' "4. [ ] KPI đánh giá nhân viên phục vụ (tốc độ ra bill, điểm hài lòng, doanh thu món đẩy bán)."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
