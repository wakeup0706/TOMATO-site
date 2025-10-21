function acfInsertCustomFieldAsset(html, id, preview_html, asset_id) {
    if (!asset_id) {
        asset_id = '';
    }
    var val_id = id.substr(4, id.length - 4);
    jQuery('#' + val_id).val(asset_id);
    if (!preview_html) {
        preview_html = html ? html : '';
     }
    try {   
        var enc = document.createElement('div');
        enc.innerHTML = preview_html;
        var form = enc.getElementsByTagName('form')[0];
        jQuery('#' + id + '_preview').html(form ? form.innerHTML : preview_html);
    } catch(e) { 
        log.error(e);
    };

    var remove_button = jQuery('#' + id + '_remove_asset');
    if (remove_button && html) {
        remove_button.removeClass('hidden');
    }
    else if (remove_button) {
        remove_button.addClass('hidden');
    }
}
