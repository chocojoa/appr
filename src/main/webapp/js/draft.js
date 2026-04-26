function addApprover() {
    const avail = document.getElementById('availApprovers');
    const selected = document.getElementById('selectedApprovers');
    Array.from(avail.selectedOptions).forEach(option => {
        if (!Array.from(selected.options).some(o => o.value === option.value)) {
            selected.add(new Option(option.text, option.value));
        }
    });
    avail.selectedIndex = -1;
}

function removeApprover() {
    const selected = document.getElementById('selectedApprovers');
    Array.from(selected.selectedOptions).forEach(option => option.remove());
}

function moveUp() {
    const selected = document.getElementById('selectedApprovers');
    const options = Array.from(selected.options);
    for (let i = 1; i < options.length; i++) {
        if (options[i].selected && !options[i - 1].selected) {
            selected.insertBefore(options[i], options[i - 1]);
        }
    }
}

function moveDown() {
    const selected = document.getElementById('selectedApprovers');
    const options = Array.from(selected.options);
    for (let i = options.length - 2; i >= 0; i--) {
        if (options[i].selected && !options[i + 1].selected) {
            selected.insertBefore(options[i + 1], options[i]);
        }
    }
}

function fetchDefaultApprovers() {
    const formId = document.getElementById('formId').value;
    const drafterId = document.getElementById('drafterId').value;
    if (!formId || !drafterId) {
        return;
    }

    fetch('/appr/api/default-approvers?formId=' + formId + '&drafterId=' + drafterId)
        .then(function(response) { return response.json(); })
        .then(function(data) {
            const selected = document.getElementById('selectedApprovers');
            selected.innerHTML = '';

            const selfExcluded = [];
            data.forEach(function(user) {
                if (user.userId === drafterId) {
                    selfExcluded.push(user.userNm + ' (' + user.positionNm + ')');
                } else {
                    selected.add(new Option(user.userNm + ' (' + user.positionNm + ')', user.userId));
                }
            });

            const added = selected.options.length;
            if (added === 0 && data.length === 0) {
                alert('해당 양식에 설정된 자동 결재선 규칙이 없습니다.\n[관리자] 결재 규칙 관리에서 먼저 규칙을 등록해 주세요.');
            } else if (added === 0 && selfExcluded.length > 0) {
                alert('자동 결재선에서 기안자 본인(' + selfExcluded.join(', ') + ')이 결재자로 지정되어 제외되었습니다.\n상위 결재자를 직접 지정해 주세요.');
            } else if (selfExcluded.length > 0) {
                alert('기안자 본인(' + selfExcluded.join(', ') + ')은 결재자에서 자동 제외되었습니다.');
            }
        })
        .catch(function(err) {
            console.error('자동 결재선 로딩 실패:', err);
            alert('자동 결재선 로딩 중 오류가 발생했습니다.');
        });
}

document.addEventListener('DOMContentLoaded', function() {
    document.querySelector('form').addEventListener('submit', function(e) {
        const selected = document.getElementById('selectedApprovers');
        if (selected.options.length === 0) {
            alert('결재선을 1명 이상 지정해주세요.');
            e.preventDefault();
            return;
        }
        Array.from(selected.options).forEach(function(opt) { opt.selected = true; });
    });
});
