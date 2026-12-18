<#
.SYNOPSIS
PowerShell runner for standalone skill repository fnb-restaurant-service-sequence.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fnb-restaurant-service-sequence'
)

$ErrorActionPreference = 'Stop'
$SkillId = '310'
$SkillSlug = 'fnb-restaurant-service-sequence'
$RepoUrl = 'https://github.com/vbc-official/fnb-restaurant-service-sequence.git'

$RequiredInputs = @(
    @{ Field = 'Mô hình & phân khúc nhà hàng'; Detail = 'Casual Dining, Fine Dining, Lẩu/Nướng, Quán nhậu hay Cafe bistro để xác định mức độ trang trọng.' },
    @{ Field = 'Thực đơn & món cần đẩy bán'; Detail = 'Danh sách các món chủ lực (Stars), món lãi cao (Puzzles), đồ uống kèm và món tráng miệng.' },
    @{ Field = 'Sơ đồ bàn & phân khu (Station)'; Detail = 'Số lượng bàn mỗi nhân viên phụ trách và quy trình hỗ trợ chéo giữa runner (người chạy món) và server (người chăm sóc bàn).' },
    @{ Field = 'Thời gian chuẩn chế biến'; Detail = 'Thời gian bếp/bar cần để ra món khai vị, món chính và đồ uống trong giờ bình thường và cao điểm.' }
)
$Checklist = @(
    'Tài liệu SOP Quy trình phục vụ bàn 10 bước chuẩn hóa kèm tiêu chuẩn thời gian (Service Timing).',
    'Bộ kịch bản câu thoại gợi ý món (Upsell Scripts) cho từng tình huống (khách đi 2 người, gia đình, tiếp khách).',
    'Thẻ kiểm tra chất lượng phục vụ (Service Observation Checklist) dành cho Quản lý ca.',
    'KPI đánh giá nhân viên phục vụ (tốc độ ra bill, điểm hài lòng, doanh thu món đẩy bán).'
)

$WorkflowSteps = @(
    @{ Step = 'Bước 1-3: Đón khách, xếp bàn và chào hỏi ban đầu'; Actions = @('Đón khách tại cửa trong vòng 15 giây với nụ cười, kiểm tra thông tin đặt bàn hoặc số lượng khách (bao gồm ghế trẻ em nếu có).', 'Dẫn khách vào bàn, kéo ghế (nếu mô hình phù hợp), trao thực đơn đã mở sẵn trang đồ uống/món đặc trưng và rót nước lọc chào mừng trong vòng 2 phút.') },
    @{ Step = 'Bước 4-5: Tư vấn thực đơn, ghi order và kích hoạt Upsell tự nhiên'; Actions = @('Áp dụng kỹ thuật Suggestive Selling: gợi ý cụ thể 1-2 món bán chạy hoặc combo phù hợp với số lượng khách, gợi ý đồ uống đi kèm và món thêm (topping/side dish).', 'Xác nhận lại toàn bộ order (Repeat Order), hỏi rõ yêu cầu dị ứng thực phẩm hoặc mức độ cay/chín, sau đó nhập POS ngay lập tức.') },
    @{ Step = 'Bước 6-7: Phục vụ đồ uống, lên món và kiểm tra hài lòng (2-Minute Check)'; Actions = @('Phục vụ đồ uống trước (trong 5 phút), khai vị (trong 10-12 phút) và món chính (trong 18-25 phút) theo đúng quy tắc ưu tiên phụ nữ, trẻ em, người lớn tuổi.', 'Quay lại bàn kiểm tra sự hài lòng sau khi khách ăn được 2 miếng hoặc 2 phút (2-Minute Check) để xử lý kịp thời nếu món chưa vừa miệng.') },
    @{ Step = 'Bước 8-9: Dọn bàn, gợi ý tráng miệng và thanh toán nhanh'; Actions = @('Thu dọn đĩa bẩn khi cả bàn đã dùng xong (tránh dọn khi người khác vẫn đang ăn ở mô hình trang trọng), lau sạch bàn và gợi ý món tráng miệng/cà phê.', 'Khi khách yêu cầu thanh toán, mang hóa đơn kiểm tra lại cẩn thận trong vòng 2-3 phút, hỗ trợ đa dạng phương thức thanh toán và hoàn tiền thừa ngay.') },
    @{ Step = 'Bước 10: Tiễn khách, xin đánh giá và dọn bàn (Table Turnaround)'; Actions = @('Cảm ơn khách bằng ánh mắt thân thiện, nhắc khách kiểm tra tư trang cá nhân và mời đặt thẻ tích điểm/đánh giá QR nếu hài lòng.', 'Dọn dẹp và setup lại bàn sạch sẽ sẵn sàng đón khách mới trong vòng 3-5 phút.') }
)
$Rules = @(
    'Quy tắc 15 giây - 2 phút - 5 phút: Chào đón trong 15 giây, tiếp cận bàn trong 2 phút, ra đồ uống trong 5 phút.',
    'Giá trị hóa đơn trung bình (Average Check) = Tổng doanh thu / Tổng số khách (PPA) hoặc Tổng số hóa đơn (AOV).',
    'Quy tắc kiểm tra hài lòng: Hỏi câu mở hoặc cụ thể (''Dạ món bò sốt tiêu hôm nay độ chín đã vừa ý anh/chị chưa ạ?'') thay vì hỏi chung chung khi khách đang nhai.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Chuẩn hóa quy trình phục vụ bàn (Service Sequence) và tăng giá trị bill'
            Category = 'F&B, Nhà hàng, Khách sạn & Du lịch'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
