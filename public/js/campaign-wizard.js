(function () {
    // 1. Format Rupiah Otomatis
    function formatRupiahNumber(val) {
        const num = String(val || '').replace(/[^0-9]/g, '');
        if (!num) return '';
        return num.replace(/\B(?=(\d{3})+(?!\d))/g, '.');
    }

    document.querySelectorAll('.js-rupiah').forEach(input => {
        input.addEventListener('input', function () {
            this.value = formatRupiahNumber(this.value);
            if (this.classList.contains('js-rab-nominal')) {
                updateRabTotal();
            }
        });
    });

    // 2. Character Counter (0/1000)
    const narasiInput = document.getElementById('narasiInput');
    const narasiCounter = document.getElementById('narasiCounter');
    if (narasiInput && narasiCounter) {
        const updateCounter = () => {
            if (narasiInput.value.length > 1000) {
                narasiInput.value = narasiInput.value.slice(0, 1000);
            }
            narasiCounter.textContent = `${narasiInput.value.length}/1000`;
        };
        narasiInput.addEventListener('input', updateCounter);
        updateCounter();
    }

    // 3. Rencana Anggaran Biaya (RAB) Dynamic Rows
    const rabContainer = document.getElementById('rabRowsContainer');
    const addRabBtn = document.getElementById('addRabRowBtn');
    const rabTotalEl = document.getElementById('rabTotalDisplay');

    function updateRabTotal() {
        if (!rabTotalEl) return;
        let total = 0;
        document.querySelectorAll('.js-rab-nominal').forEach(inp => {
            const n = parseInt(String(inp.value || '').replace(/[^0-9]/g, ''), 10);
            if (!isNaN(n)) total += n;
        });
        rabTotalEl.textContent = total > 0 ? 'Rp ' + formatRupiahNumber(total) : '-';
    }

    function reindexRabRows() {
        if (!rabContainer) return;
        const rows = rabContainer.querySelectorAll('.rab-row');
        rows.forEach((row, idx) => {
            const lbl = row.querySelector('.rab-row-label');
            if (lbl) lbl.textContent = `Pengeluaran #${idx + 1}`;
            const delBtn = row.querySelector('.rab-delete-btn');
            if (delBtn) delBtn.style.visibility = rows.length === 1 ? 'hidden' : 'visible';
        });
        updateRabTotal();
    }

    if (addRabBtn && rabContainer) {
        addRabBtn.addEventListener('click', function () {
            const idx = rabContainer.querySelectorAll('.rab-row').length + 1;
            const div = document.createElement('div');
            div.className = 'rab-row';
            div.innerHTML = `
                <div class="rab-desc-wrap">
                    <span class="rab-row-label">Pengeluaran #${idx}</span>
                    <input type="text" name="rab_deskripsi[]" class="wiz-input" placeholder="Deskripsi pengeluaran...">
                </div>
                <div class="rab-nom-wrap">
                    <span class="rab-rp">Rp</span>
                    <input type="text" name="rab_nominal[]" class="wiz-input js-rab-nominal" placeholder="0">
                </div>
                <button type="button" class="rab-delete-btn" title="Hapus baris">&times;</button>
            `;
            rabContainer.appendChild(div);
            div.querySelector('.js-rab-nominal').addEventListener('input', function () {
                this.value = formatRupiahNumber(this.value);
                updateRabTotal();
            });
            div.querySelector('.rab-delete-btn').addEventListener('click', function () {
                div.remove();
                reindexRabRows();
            });
            reindexRabRows();
        });
        reindexRabRows();
    }

    // 4. Upload Foto Utama & Kondisi Medis (Max 5, URL.createObjectURL)
    const photoInput = document.getElementById('campaignPhotosInput');
    const photoError = document.getElementById('photoUploadError');
    let uploadedPhotos = [];

    function renderPhotoSlots() {
        const mainSlot = document.getElementById('mainPhotoSlot');
        const thumbSlots = document.querySelectorAll('.photo-thumb-slot');
        if (!mainSlot) return;

        if (uploadedPhotos[0]) {
            mainSlot.classList.add('has-image');
            mainSlot.innerHTML = `
                <img src="${uploadedPhotos[0].url}" alt="Foto Utama">
                <button type="button" class="photo-remove-btn" data-idx="0">&times;</button>
            `;
        } else {
            mainSlot.classList.remove('has-image');
            mainSlot.innerHTML = `
                <span class="photo-empty-icon">+</span>
                <span class="photo-empty-title">Unggah foto utama</span>
                <span class="photo-empty-sub">JPG/PNG, maks. 2 MB</span>
            `;
        }

        thumbSlots.forEach((slot, i) => {
            const photoIdx = i + 1;
            if (uploadedPhotos[photoIdx]) {
                slot.classList.add('has-image');
                slot.innerHTML = `
                    <img src="${uploadedPhotos[photoIdx].url}" alt="Foto ${photoIdx + 1}" title="Klik untuk jadikan foto utama">
                    <button type="button" class="photo-remove-btn" data-idx="${photoIdx}">&times;</button>
                `;
            } else {
                slot.classList.remove('has-image');
                slot.innerHTML = `<span class="photo-empty-icon">+</span>`;
            }
        });

        document.querySelectorAll('.photo-remove-btn').forEach(btn => {
            btn.addEventListener('click', function (e) {
                e.stopPropagation();
                const idx = parseInt(this.dataset.idx, 10);
                URL.revokeObjectURL(uploadedPhotos[idx].url);
                uploadedPhotos.splice(idx, 1);
                renderPhotoSlots();
            });
        });

        thumbSlots.forEach((slot, i) => {
            slot.onclick = function () {
                const idx = i + 1;
                if (uploadedPhotos[idx]) {
                    const temp = uploadedPhotos[0];
                    uploadedPhotos[0] = uploadedPhotos[idx];
                    uploadedPhotos[idx] = temp;
                    renderPhotoSlots();
                } else if (photoInput) {
                    photoInput.click();
                }
            };
        });
    }

    if (photoInput) {
        document.getElementById('mainPhotoSlot')?.addEventListener('click', () => {
            if (!uploadedPhotos[0]) photoInput.click();
        });
        photoInput.addEventListener('change', function () {
            if (photoError) photoError.textContent = '';
            Array.from(this.files).forEach(file => {
                if (uploadedPhotos.length >= 5) return;
                if (!['image/jpeg', 'image/png'].includes(file.type)) {
                    if (photoError) photoError.textContent = 'Format foto harus JPG atau PNG.';
                    return;
                }
                if (file.size > 2 * 1024 * 1024) {
                    if (photoError) photoError.textContent = `Ukuran ${file.name} melebihi 2 MB.`;
                    return;
                }
                uploadedPhotos.push({ file, url: URL.createObjectURL(file) });
            });
            this.value = '';
            renderPhotoSlots();
        });
        renderPhotoSlots();
    }

    // 5. Step 3: Upload Dokumen Legalitas (Dropzone -> Thumbnail list)
    const docCards = document.querySelectorAll('.doc-upload-card');
    const docProgressText = document.getElementById('docProgressText');
    const docProgressFill = document.getElementById('docProgressFill');

    function updateDocProgress() {
        if (!docCards.length) return;
        let filled = 0;
        docCards.forEach(card => {
            if (card._files && card._files.length > 0) filled++;
        });
        const total = docCards.length;
        if (docProgressText) docProgressText.textContent = `${filled} dari ${total} terunggah`;
        if (docProgressFill) docProgressFill.style.width = `${(filled / total) * 100}%`;
    }

    function renderDocCard(card) {
        const files = card._files || [];
        const zone = card.querySelector('.doc-dropzone');
        const list = card.querySelector('.doc-thumbs-row');
        if (!zone || !list) return;

        if (files.length === 0) {
            zone.style.display = 'flex';
            list.style.display = 'none';
            list.innerHTML = '';
        } else {
            zone.style.display = 'none';
            list.style.display = 'flex';
            list.innerHTML = files.map((f, idx) => {
                const shortName = f.name.length > 10 ? f.name.slice(0, 8) + '...' : f.name;
                return `
                    <div class="doc-thumb-box" title="${f.name}">
                        <button type="button" class="doc-thumb-remove" data-idx="${idx}">&times;</button>
                        <div class="doc-thumb-icon">DOC</div>
                        <div class="doc-thumb-name">${shortName}</div>
                    </div>
                `;
            }).join('') + `
                <button type="button" class="doc-thumb-add" title="Tambah file lagi">+</button>
            `;

            list.querySelectorAll('.doc-thumb-remove').forEach(btn => {
                btn.addEventListener('click', function () {
                    const idx = parseInt(this.dataset.idx, 10);
                    card._files.splice(idx, 1);
                    renderDocCard(card);
                    updateDocProgress();
                });
            });
            list.querySelector('.doc-thumb-add')?.addEventListener('click', () => {
                card.querySelector('.doc-file-input')?.click();
            });
        }
    }

    docCards.forEach(card => {
        card._files = [];
        const input = card.querySelector('.doc-file-input');
        const zone = card.querySelector('.doc-dropzone');
        const errEl = card.querySelector('.doc-error-msg');

        function handleFiles(fileList) {
            if (errEl) errEl.textContent = '';
            Array.from(fileList).forEach(file => {
                if (!['application/pdf', 'image/jpeg', 'image/png'].includes(file.type)) {
                    if (errEl) errEl.textContent = 'Format file harus PDF, JPG, atau PNG.';
                    return;
                }
                if (file.size > 2 * 1024 * 1024) {
                    if (errEl) errEl.textContent = `Ukuran ${file.name} melebihi 2 MB.`;
                    return;
                }
                card._files.push(file);
            });
            renderDocCard(card);
            updateDocProgress();
        }

        zone?.addEventListener('click', () => input?.click());
        zone?.addEventListener('dragover', (e) => { e.preventDefault(); zone.classList.add('dragover'); });
        zone?.addEventListener('dragleave', () => zone.classList.remove('dragover'));
        zone?.addEventListener('drop', (e) => {
            e.preventDefault();
            zone.classList.remove('dragover');
            handleFiles(e.dataTransfer.files);
        });
        input?.addEventListener('change', function () {
            handleFiles(this.files);
            this.value = '';
        });
        renderDocCard(card);
    });
    updateDocProgress();
})();
