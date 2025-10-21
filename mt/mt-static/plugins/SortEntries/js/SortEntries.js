/*
 * SortEntries.js / Sort Entries - Movable Type Plugin
 *
 * Copyright (c) 2010 Tomohiro Okuwaki (http://www.tinybeans.net/blog/)
 * Licensed under __lisence__:
 * __lisence_url__
 *
 * Since:   2009-12-03
 * Update:  2010-03-08
 * Comment: 
 *
 * jQuery 1.3.2
 * 
 */

jQuery(function($){
// Initialize
    var pluginPath = staticWebPath + 'plugins/SortEntries/';
    var jsonVal = $('#json').val();
    var sortedIDs = $('#sort_ids').val();

    var upBtn = $('<a/>').addClass('up')
                         .attr('href','#')
                         .append('<img src="' + pluginPath + 'img/up.png" alt="up" width="16" height="16" />')
                         .click(function(e){
                             e.preventDefault();
                             var crtLi = $(this).parent('li');
                             var preLi = crtLi.prev('li');
                             preLi.before(crtLi);
                         });
    var downBtn = $('<a/>').addClass('down')
                           .attr('href','#')
                           .append('<img src="' + pluginPath + 'img/down.png" alt="down" width="16" height="16" />')
                           .click(function(e){
                               e.preventDefault();
                               var crtLi = $(this).parent('li');
                               var nxtLi = crtLi.next('li');
                               nxtLi.after(crtLi);
                           });
    var delBtn = $('<a/>').addClass('del')
                         .attr('href','#')
                         .append('<img src="' + pluginPath + 'img/delete.png" alt="delete" width="16" height="16" />')
                         .click(function(e){
                             e.preventDefault();
                             var crtLi = $(this).parent('li');
                             var title = crtLi.attr('title');
                             crtLi.remove();
                             $('#' + title).show();
                         });
    var allClear = $('<a/>').attr('id','all-clear')
                            .addClass('option')
                            .click(function(){
                                $('#sort-box li a').click();
                            })
                            .text('すべてクリア');
    var filterOpen = $('<a/>').attr('id','sort-filter-open')
                              .addClass('option')
                              .click(function(){
                                  $('#sort-filter').slideToggle(function(){
                                      if ($(this).is(':visible')) {
                                          $('li', '#entry-box').addClass('hide');
                                          $('input:checked', this).each(function(){
                                              var catClass = '.' + $(this).val();
                                              $(catClass, '#entry-box').removeClass('hide');
                                          });
                                      } else {
                                          $('li', '#entry-box').removeClass('hide');
                                      }
                                  });
                                  
                              })
                              .text('カテゴリフィルター');


// Insert elements
    $('label#sort-box-label').after(allClear);
    $('label#entry-box-label').after(filterOpen);

// Events
    // Click "#entry-box li a"
    $('a','#entry-box').live('click', function(e){
        e.preventDefault();
        var li = $(this).parent('li');
        var id = li.attr('id');
        var cloneLi = li
            .clone()
            .removeAttr('id')
            .attr('title',id)
            /* .prepend('<span class="number"></span>') */
            .append(upBtn.clone(true))
            .append(delBtn.clone(true))
            .append(downBtn.clone(true));
        li.hide();     
        $('#sort-box').append(cloneLi);
    });
    
    // Click "submit"
    $('#submit-sort').click(function(){
        var ids = new Array();
        var ttls = new Array();
        $('#sort-box li').each(function(i){
            var id = $(this).attr('title');
            var ttl = $('a', this).text();
            ids[i] = id.replace("entry-","");
            var num = i + 1;
            if (num < 10) {
                num = '0' + num; 
            }
            ttls[i] = num + ' ' + ttl;
        });
        $('#sort_ids').val(ids.join(','));
        $('#sort_ttls').val(ttls.join('<br />'));
    });
    
    // Filter
    $('input:checkbox', '#sort-filter')
        .hover(function(){
                $(this).parent('span').css('background-color','#ffff99');
            }, function(){
                $(this).parent('span').css('background-color','transparent');
            }
        )
        .click(function(){
            var catClass = '.' + $(this).val();
            if ($(this).is(':checked')) {
                $(catClass, '#entry-box').removeClass('hide');
            } else {
                $(catClass, '#entry-box').addClass('hide');
            }
        });
    
    // List up sorted entries
    if (!(jsonVal)) {
        if (sortedIDs) {
            var ids = new Array();
            ids = sortedIDs.split(',');
            for (var i=0; i<ids.length; i++) {
                var id = '#entry-' + ids[i];
                $('a', id).click();
            }
        }
    }

// Ajax
    if (jsonVal) {
        $.ajax({
            url: $('#json').val(),
            type: 'GET',
            dataType: "json",
            cache: true,
    		timeout: 3000,
    		error: function(){
    	        alert("ファイルの読み込みに失敗しました");
    	    },
            success: function (data) {
                var entries = new Array();
                entries = data['entries'];
    	        for (var i=0; i<entries.length; i++) {
        	        $('#entry-box').append(entries[i]);
    	        }
   	            // List up sorted entries
                if (sortedIDs) {
                    var ids = new Array();
                    ids = sortedIDs.split(',');
                    for (var i=0; i<ids.length; i++) {
                        var id = '#entry-' + ids[i];
                        $(id).find('a').click();
                    }
                }

            }
        });
    }

});