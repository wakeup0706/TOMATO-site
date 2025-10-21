/*
	Last update : 2019/03/29
	書き方サンプルは下部にあります
*/

/* 色々と追加で読み込むモジュールの類 */
document.write('<script src="./mt-static/plugins/MTAppjQueryPlus/MTAppjQueryPlus.js" type="text/javascript"></script>');
/* カレンダー時に有効にする */
document.write('<script src="./mt-static/plugins/MTAppjQueryPlus/jquery.calendar-min.js" type="text/javascript"></script>');

jQuery(function($) {
	// ブログIDを取得
	var blogId = $('#blog-id').val();
	if(blogId == undefined){
		blogId = $('input[name="blog_id"]').val();
	}
	// ブログIDを整数に変換
	blogId = parseInt(blogId);
	//ユーザ名、ユーザID(MTAuthorIDの取得)
	if($("li").is("#user")) {
		var usrGreet = $('#user a').text().trim();
		var usrGreet_id = $('#user a').attr("href").slice(-1);
	}

	//*** エントリー投稿画面の余分な要素の削除など、細かい設定 ***//
	if($("body").is("#edit-entry")){
		//本文の高さを調整
		$("#edit-entry #editor-content-textarea").css("height","300px").parent().css("height","305px");
		//ブログ記事アイテムの移動
		$("#edit-entry #assets-field").insertAfter("#title-field");
		//カテゴリの追加を非表示
		$("#category-selector .category-selector-header").hide();
		//タイトル必須
		$("#edit-entry #title-field #title").prop('required', true);
		//公開タブを一番下に移動（好みで）
		//$("#edit-entry #entry-publishing-widget").appendTo("#main-content-inner");
	}
	//表示オプションを隠す
	$("#display-options").hide();
	//コメント・トラックバック非表示
	$('#feedback-field').hide();
	//カテゴリ非表示
	$("#edit-entry #entry-category-widget").hide();
	//カテゴリートラックバックの非表示
	if($("body").is("#edit-category")){
		$('body fieldset#category-ping').css("display","none");
		$('body #disabled-field').css("display","none");
	}
	//商品グループの高さ調整
	if($("body").is(".main-screen")){
		$("#sort-entries fieldset").css("margin-bottom","1em");
		$("#sort-box-field ol#sort-box").css("height","300");
		$("#entry-box-field ul#entry-box").css("height","300");
		$("#excerpt-field textarea#excerpt").addClass("height100");
		$("#json-field").hide();
	}
	//アイテム一覧の注意文
	if($("body").is("#list-asset")){
		$("h1#page-title").after('<div id="generic-error" class="msg msg-alert first-child last-child"><p class="msg-text first-child last-child">公開している画像は削除しないで下さい</p></div>');
	}

	// ブログIDごとに、｢サイトに表示｣ を押した際のリンク先を変更
	$('#view-site a').attr("href","/");
	// entrymoreを消す
	$('#text-field div.tab').eq(1).css("display","none");
	// 本文内で画像をアップロードする際のポップアップウィンドウで元の大きさの画像にリンクします。 のチェック欄を非表示にする。
	$('#link_to_popup-field').css({position:'absolute',top:'-9999px',left:'-9999px'});
	// カテゴリのトラックバックを非表示
	if($("body").is("#edit-category")){
		$("#category-details-content fieldset").eq(1).hide().end().eq(2).hide();
	}

	//テキストフォーマットを隠す
	$("#field-convert_breaks").hide();


	//*** ブログIDで処理分け ***//
	switch(blogId)
	{
		// 新着情報（NEWS）
		case 2:
		//ブログ記事投稿画面で使えるマルチアップローダー
		//$.MTAppEnableUploadify();

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,image01',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 NEWS 】 タイトルを入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '【 NEWS 】 本文を入力',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'image01',
				label: '【 NEWS 】 一覧に表示する画像を追加',
				hint: '',
				show_field:1
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

		}
		break;

		// よくある質問
		case 3:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,assets,imglayout,excerpt',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 よくある質問 】 質問の内容を入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: 'キーワード',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'textarea01',
				label: '【 よくある質問 】 回答を入力',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'imglayout',
				label: '【 よくある質問 】 画像の位置を選択',
				show_field:1
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

		}
		break;

		// お客様の声
		case 4:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,input01,assets,imglayout,textarea01',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 お客様の声 】 タイトルを入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: 'キーワード',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'textarea01',
				label: '【 お客様の声 】 頂いた声の内容を入力',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'imglayout',
				label: '【 お客様の声 】 画像の位置を選択',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'input01',
				label: '【 お客様の声 】 お客様の情報を入力　例）〇〇市在住　主婦　40代女性',
				show_field:1
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

		}
		break;

		// 商品一覧
		case 5:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,assets,keywords,item_option_field_1,item_option_field_2,item_stock,item_stock_message,textarea01,table01,textarea02',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 商品一覧 】 商品名を入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: '価格を入力',
				hint: '',
				show_field:1
			});
			$("#keywords").css({width:'200px'});
			$("#keywords").after("<div style=\"margin-top:3px;color:#999999;\"><i>半角数字のみ入力、カンマ不要</i></div>");
			//$("#keywords").after("<span>円</span>").css({marginRight:'5px'});
			$("#keywords").before("<span>￥</span>").css({marginLeft:'3px'});
			$.MTAppCustomize({
				basename: 'excerpt',
				label: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'table01',
				label: '表を作成',
				show_field:0
			});
			$("#table01").MTAppTableConverter({
				colcnt:2,
				type:'textarea',
				thead:'<tr><th>項目名を入力</th><th>内容を入力</th><th style="width:3em;"></th></tr>'
			});
			$.MTAppCustomize({
				basename: 'textarea01',
				label: '【 商品一覧 】 商品の説明文を入力',
				hint: '',
				show_field:1
			});
			$("#edit-entry #textarea01").css("min-height","10em");
			$.MTAppCustomize({
				basename: 'textarea02',
				label: '商品の詳細を作成',
				show_field:0
			});
			$.MTAppsetImageviewer({url:'/mt/plugins/MTAppjQueryPlus/mtappjqueryplus.cgi',square: '0'});
			$("#textarea02").MTAppSuperMultiConverter({
				type:'textarea',
				colcnt:1,
				list:'<li class="row"><div class="imgText inner shoptext"><div class="image"><input type="image" src="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" value="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" alt="画像を選択" class="image" /></div><div class="multi-layout">画像の位置を選択<br /><select class="layout"><option value="左寄せ">左寄せ<option value="右寄せ">右寄せ<option value="中央">中央</select></div><div class="multi-text">画像の説明文<br /><textarea type="text" value="" class="comment"></textarea></div></div><div class="remove_btn"><input type="button" class="remove" value="削除" /></div></li>',
				tbody:'<ul class="MTAppMultiConverter"></ul><input type="button" class="add" value="画像を追加" />'
			});
			//スケルトンカートの不要フィールドを非表示にする
/*			$.MTAppCustomize({
				basename: 'item_name', //商品名
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'item_price', //価格
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'item_group_id', //商品グループ
				show_field:0
			});
			$("#item_stock-field").addClass('sort-enabled');
			$("#item_stock_message-field").addClass('sort-enabled');
			$("#item_weight-field").addClass('sort-enabled');
			$("#item_option_field_1-field").addClass('sort-enabled');
			$("#item_option_field_2-field").addClass('sort-enabled');
			$("#item_option_field_3-field").addClass('sort-enabled');
			$("#item_option_field_4-field").addClass('sort-enabled');
			$("#item_option_field_5-field").addClass('sort-enabled');

			//自動入力（スケルトンカートのフィールドにも念のため保存しておく）
			$("#entry_form").submit(function(){
				$("#item_name").val($("#title").val()); //商品名
				$("#item_price").val($("#keywords").val()); //価格
			});*/

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加 ※1枚目が一覧に表示されます<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

			//カテゴリを表示
			$("#edit-entry #entry-category-widget").show();
			//カテゴリー一覧をタイトルの上に移動
			$("#edit-entry #entry-category-widget").insertBefore("#title-field");
			//カテゴリのラベル書き換え
			$("#entry-category-widget .widget-label h2 span").html("商品のカテゴリを選択 <span style=\"color: #C00\">※必須</span>");

      //価格が半角数字ではない場合はエラーを出す
      $("#keywords").attr('pattern', '^[0-9]+$');
		}
		break;
/*
		// オンラインショップ
		case 6:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,assets,keywords,item_option_field_1,item_option_field_2,item_stock,item_stock_message,textarea01,table01,textarea02',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 オンラインショップ 】 商品名を入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: '価格を入力',
				hint: '',
				show_field:1
			});
			$("#keywords").css({width:'200px'});
			$("#keywords").after("<div style=\"margin-top:3px;color:#999999;\"><i>半角数字のみ入力、カンマ不要</i></div>");
			//$("#keywords").after("<span>円</span>").css({marginRight:'5px'});
			$("#keywords").before("<span>￥</span>").css({marginLeft:'3px'});
			$.MTAppCustomize({
				basename: 'excerpt',
				label: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'table01',
				label: '表を作成',
				show_field:1
			});
			$("#table01").MTAppTableConverter({
				colcnt:2,
				type:'textarea',
				thead:'<tr><th>項目名を入力</th><th>内容を入力</th><th style="width:3em;"></th></tr>'
			});
			$.MTAppCustomize({
				basename: 'textarea01',
				label: '【 オンラインショップ 】 商品の説明文を入力',
				hint: '',
				show_field:1
			});
			$("#edit-entry #textarea01").css("min-height","10em");
			$.MTAppCustomize({
				basename: 'textarea02',
				label: '商品の詳細を作成',
				show_field:1
			});
			$.MTAppsetImageviewer({url:'/mt/plugins/MTAppjQueryPlus/mtappjqueryplus.cgi',square: '0'});
			$("#textarea02").MTAppSuperMultiConverter({
				type:'textarea',
				colcnt:1,
				list:'<li class="row"><div class="imgText inner shoptext"><div class="image"><input type="image" src="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" value="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" alt="画像を選択" class="image" /></div><div class="multi-layout">画像の位置を選択<br /><select class="layout"><option value="左寄せ">左寄せ<option value="右寄せ">右寄せ<option value="中央">中央</select></div><div class="multi-text">画像の説明文<br /><textarea type="text" value="" class="comment"></textarea></div></div><div class="remove_btn"><input type="button" class="remove" value="削除" /></div></li>',
				tbody:'<ul class="MTAppMultiConverter"></ul><input type="button" class="add" value="画像を追加" />'
			});
			//スケルトンカートの不要フィールドを非表示にする
			$.MTAppCustomize({
				basename: 'item_name', //商品名
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'item_price', //価格
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'item_group_id', //商品グループ
				show_field:0
			});
			$("#item_stock-field").addClass('sort-enabled');
			$("#item_stock_message-field").addClass('sort-enabled');
			$("#item_weight-field").addClass('sort-enabled');
			$("#item_option_field_1-field").addClass('sort-enabled');
			$("#item_option_field_2-field").addClass('sort-enabled');
			$("#item_option_field_3-field").addClass('sort-enabled');
			$("#item_option_field_4-field").addClass('sort-enabled');
			$("#item_option_field_5-field").addClass('sort-enabled');

			//自動入力（スケルトンカートのフィールドにも念のため保存しておく）
			$("#entry_form").submit(function(){
				$("#item_name").val($("#title").val()); //商品名
				$("#item_price").val($("#keywords").val()); //価格
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加 ※1枚目が一覧に表示されます<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

			//カテゴリを表示
			$("#edit-entry #entry-category-widget").show();
			//カテゴリー一覧をタイトルの上に移動
			$("#edit-entry #entry-category-widget").insertBefore("#title-field");
			//カテゴリのラベル書き換え
			$("#entry-category-widget .widget-label h2 span").html("商品のカテゴリを選択 <span style=\"color: #C00\">※必須</span>");

		}
		break;

	// 営業日カレンダー
	case 3:

	if($("body").is("#edit-entry")){
		$.MTAppFieldSort({
			sort: 'title',
			insertID: 'sortable'
		});

		//ここの中には普通にjsが書ける
		$.MTAppCustomize({
			basename: 'title',
			label: 'タイトル',
			hint: '',
			show_field:0
		});
		//タイトル非表示のため、required削除
		$("#edit-entry #title-field #title").prop('required', false);
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: '【 営業日カレンダー 】 休日を選択してください',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:0
			});
			// カレンダーのUIに変更
			$("#keywords").MTAppCalendarSelector();
			// カレンダーの説明文
			$('#keywords-field').after('<p style=\"font-weight:bold; padding:0 10px 30px; margin:0;\">※更新したい月を選択してください。（来月を更新したい場合は「次の月」をクリック）<br />カレンダーは更新内容にかかわらず、今月・来月の2か月分が表示されます。<br />月が変わった場合、「再構築」をすることでカレンダーも切り替わります。</p>');
			// タイトル自動入力
			$("#entry_form").submit(function(){
				 $("#title").val($("div.caption").text() + "のカレンダー");
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

		}
		break;

		// ギャラリー
		case 4:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,assets,textarea01',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 ギャラリー 】 タイトルを入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: 'キーワード',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'textarea01',
				label: '【 ギャラリー 】 本文を入力',
				show_field:1
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加 ※1枚のみ<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

		}
		break;

		// 施工例
		case 5:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,image01,textarea02,image02,textarea03,textarea01',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 施工例 】 タイトルを入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: 'キーワード',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'textarea01',
				label: '【 施工例 】 本文を入力',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'image01',
				label: '【 Before 】 施工前の画像を追加',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'textarea02',
				label: '【 Before 】 サムネイルになる画像を追加 （件数無限）',
				show_field:1
			});
			$.MTAppsetImageviewer({url:'/mt/plugins/MTAppjQueryPlus/mtappjqueryplus.cgi',square: '0'});
			$("#textarea02").MTAppSuperMultiConverter({
				type:'textarea',
				colcnt:4,
				list:'<li class="row"><div class="imgText inner"><div class="image"><input type="image" src="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" value="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" alt="写真を選択" class="image" /></div><div><label>画像の説明文<input type="text" value="" class="title" /></label></div></div><div class="remove_btn"><input type="button" class="remove" value="削除" /></div></li>',
				tbody:'<ul class="MTAppMultiConverter"></ul><input type="button" class="add" value="画像を追加" />'
			});
			$.MTAppCustomize({
				basename: 'image02',
				label: '【 After 】 施工後の画像を追加',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'textarea03',
				label: '【 After 】 サムネイルになる画像を追加 （件数無限）',
				show_field:1
			});
			$.MTAppsetImageviewer({url:'/mt/plugins/MTAppjQueryPlus/mtappjqueryplus.cgi',square: '0'});
			$("#textarea03").MTAppSuperMultiConverter({
				type:'textarea',
				colcnt:4,
				list:'<li class="row"><div class="imgText inner"><div class="image"><input type="image" src="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" value="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" alt="写真を選択" class="image" /></div><div><label>画像の説明文<input type="text" value="" class="title" /></label></div></div><div class="remove_btn"><input type="button" class="remove" value="削除" /></div></li>',
				tbody:'<ul class="MTAppMultiConverter"></ul><input type="button" class="add" value="画像を追加" />'
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

		}
		break;

		// ブログ
		case 9:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,image01',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 ブログ 】 タイトルを入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '【 ブログ 】 本文を入力',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: 'キーワード',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'image01',
				label: '【 ブログ 】 一覧に表示する画像を追加',
				hint: '',
				show_field:1
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

		}
		break;

		// リンク集
		case 10:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,assets,keywords,textarea01',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 リンク集 】 リンク先の名称を入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: '【 リンク集 】 リンク先のURLを入力',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'textarea01',
				label: '【 リンク集 】 説明文を入力',
				show_field:1
			});
			$("#edit-entry #textarea01").css("min-height","4em");

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加 ※1枚のみ<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

			//カテゴリを表示
			$("#edit-entry #entry-category-widget").show();
			//カテゴリー一覧をタイトルの上に移動
			$("#edit-entry #entry-category-widget").insertBefore("#title-field");
			//カテゴリのラベル書き換え
			$("#entry-category-widget .widget-label h2 span").html("カテゴリを選択 <span style=\"color: #C00\">※必須</span>");
		}
		break;

		// メニュー
		case 11:

		if($("body").is("#edit-entry")){
			$.MTAppFieldSort({
				sort: 'title,assets,imglayout,textarea01,table01',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '【 メニュー 】 タイトルを入力（必須）',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: 'キーワード',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				label: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'table01',
				label: '表を作成',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'textarea01',
				label: '【 メニュー 】 本文を入力',
				show_field:1
			});
			$("#table01").MTAppTableConverter({
				colcnt:2,
				type:'textarea',
				thead:'<tr><th>項目名を入力</th><th>内容を入力</th><th style="width:3em;"></th></tr>'
			});
			$.MTAppCustomize({
				basename: 'imglayout',
				label: '画像の位置を選択',
				show_field: 1
			});

			//画像のラベル書き換え
			$("#assets-field .widget-header h2 span").html("画像を追加<br /><span class=\"comment\">追加 → 新規ファイルのアップロード → 【ファイルの選択】又は【参照】 → 画像を選択して下さい → 開く → アップロード</span>");

		}
		break;
*/
	}

	//*** master以外の場合に行う処理 ***//
	if(usrGreet_id > 1){
		//ウェブサイトを選択出来ないようにする
		$("#current-website em").text($("#current-website a").text());

		//セレクタメニューから、ダッシュボードとシステムメニューを除外する
		$("#scope-selector li.user-dashboard,#scope-selector li.system-overview,#scope-selector span.sticky-label").hide();

		//ユーザーをクリックできないようにする
		$('#user a span.username').unwrap();

		//コメント・トラックバック非表示
		$('#feedback-field').hide();
	}

	//*** ブログ記事アイテムの並び替え機能 (jQuery.Sortable使用） ***//
	$.MTAppEntryAssetsSort();
	//*** 画像アップロード時の日本語ファイル判定処理 ***これが原因でアップロードが出来とらん//
	$.MTAppUploadValidater();
	//*** ブログ記事の並び替え機能 (jQuery.Sortable使用） ***//
	//$.MTAppEntrySort();

});


// ■書き方サンプル■
/*
function categoryid(target){
	var cat_arr=new Array();
	var category=eval(MT.App.categoryList);

	for(i=0; i<category.length; i++){
		if(category[i].id){
			cat_arr[i]=category[i].id;
		}
	}
	return cat_arr[target];
}
*/

/*
if($("body").is("#edit-page")){
	//本文の高さを調整する（入力内容を制限したい時に）
	$("#edit-page #editor-content-textarea").css("height","1050px").parent().css("height","1055px");
	$("#cke_contents_editor-content-textarea").css("height","1050px");
	$.MTAppCustomize({
		basename: 'more',
		show_field: 'hide',
		show_parent: 'show'
	});
	//テキストフォーマットを隠す
	$("#field-convert_breaks").hide();
}
*/

/*
//==============================================================
//show_field: 1 を復活させました。
//カテゴリーで表示を切り替える際に保存された記事でもう一度切り替えますと
//show/hideでは切り替わらなかったため
//==============================================================

//==============================================================
// vars
//==============================================================
blogID = ウェブサイト・ブログの場合はそれぞれのブログID、それ以外は0
authorID = 著者ID


■MTAppjQueryの書き方サンプル■
//==============================================================
// $.MTAppCustomize();
//==============================================================
			$.MTAppCustomize({
				basename:   'title/body/more/tags/keywords/excerpt/status/publishing/category/feedback/assets or Customfield's basename',
				label:      '変更後のラベル',
				hint:       'マウスオーバーしたときに表示されるヒント',
				show_field: 1 フィールドを非表示にする場合は 0,
				custom:     0 カスタムフィールドの場合のみ 1,
				widget:     0 ウィジェットの場合のみ 1
			});

//==============================================================
// $.MTAppMultiCheckbox();
//==============================================================
			$.MTAppMultiCheckbox({
				basename: 'keywords',
				label:    'Moveble Type,TypePad,MTOS,VOX',
				custom:   0,
				debug:    0
			});

//==============================================================
// $.MTAppFieldSort();
//==============================================================
			$.MTAppFieldSort({
				sort: 'title,text,tags,excerpt,keywords'またはカスタムフィールドのbasenameを並び順にカンマ区切りで書く
				insertID: '並べ替えるフィールドを包含する要素のid属性'
			});

//==============================================================
// $.MTAppMsg();
//==============================================================
			$.MTAppAppMsg({
				msg:  '表示させるメッセージ',
				type: 'info/success/error'
			});

//==============================================================
// $.MTAppInCats();
//==============================================================
			$.MTAppInCats({
				categories: '1,2,3', 適用したいカテゴリID。複数の場合はカンマ区切り。
				code      : function(){ そのカテゴリに適用したい動作を書く }
			});

*/


/*
■MTAppjQueryPlusの書き方サンプル■
//==============================================================
// MTAppCalendarSelector
//==============================================================
// 単一行のカスタムフィールドをカレンダー形式の入力UIに変更するjs

			$("#customfield_calender_option1").MTAppCalendarSelector();


//==============================================================
// MTAppSelectBox
//==============================================================
// 単一行のカスタムフィールドをセレクトボックにするjs

			$("#keywords").MTAppSelectBox({label:'大,小,無'});

//==============================================================
// MTAppTableConverter
//==============================================================
// ##区切りのテキスト→テキストエリアに展開するjs
// options.type: text/textarea (単1行と複数行)
// options.thead (見出し)
// options.preset 初期値

			$("#excerpt").MTAppTableConverter({
				colcnt:2,
				type:'textarea',
				preset: '項目1##\n項目2##\n',
				thead:'<tr><th>項目</th><th>内容</th><th style="width:3em;"></th></tr>'
			});

//==============================================================
// MTAppImageViewer
//==============================================================
			$.MTAppsetImageviewer({
				url:'/mt/plugins/MTAppjQueryPlus/mtappjqueryplus.cgi',square: '0'});

//==============================================================
// MTAppImageViewer + MTAppMultiConverter
//==============================================================
// ##区切りのテキスト→テキストエリアに展開するjs 画像フィールド対応版

			$.MTAppsetImageviewer({url:'/mt/plugins/MTAppjQueryPlus/mtappjqueryplus.cgi',square: '0'});
			$("#excerpt").MTAppMultiConverter({
				type:'textarea',
				tbody:'<ul class="MTAppMultiConverter"><li class="row"><div class="imgText inner"><div class="image"><input type="image" src="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" value="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" alt="写真を選択" class="image" /></div><div><label>タイトル<input type="text" value="" class="title" /></label></div><div><label>内容<textarea class="comment"></textarea></label></div></div><div class="remove_btn"><input type="button" class="remove" value="削除" /></div></li></ul><input type="button" class="add" value="追加" />'
			});

//==============================================================
// MTAppImageViewer + MTAppSuperMultiConverter
//==============================================================
// ##区切りのテキスト→テキストエリアに展開するjs 画像フィールド対応版

			$.MTAppsetImageviewer({url:'/mt/plugins/MTAppjQueryPlus/mtappjqueryplus.cgi',square: '0'});
			$("#excerpt").MTAppSuperMultiConverter({
				type:'textarea',
				colcnt:5,
				list:'<li class="row"><div class="imgText inner"><div class="image"><input type="image" src="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" value="/mt/mt-static/plugins/MTAppjQueryPlus/image_select_default.jpg" alt="写真を選択" class="image" /></div><div><label>画像の説明文<input type="text" value="" class="title" /></label></div></div><div class="remove_btn"><input type="button" class="remove" value="削除" /></div></li>',
				tbody:'<ul class="MTAppMultiConverter"></ul><input type="button" class="add" value="画像を追加する" />'
			});

//==============================================================
// 更新ボタンをクリックした時の処理
//==============================================================
			$("#entry_form").submit(function(){
				$("#title").val($("#keywords").val());
			});
*/

/*
	switch(blogId)
	{
		// 新着情報
		case 2:
		//ブログ記事投稿画面で使えるマルチアップローダー
		//$.MTAppEnableUploadify();

		if($("body").is("#edit-entry")){
			//本文の高さを調整する（入力内容を制限したい時に）
			$("#edit-entry #editor-content-textarea").css("height","200px").parent().css("height","205px");
			//テキストフォーマットを隠す
			$("#field-convert_breaks").hide();
			$.MTAppFieldSort({
				sort: 'title,assets',
				insertID: 'sortable'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: 'タイトル',
				hint: '',
				show_field:1
			});
			//show_field:1 表示の際はmoreも1非表示はmoreは0
			$.MTAppCustomize({
				basename: 'body',
				label: '本文',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'more',
				label: '',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '画像',
				hint: '',
				show_field:1
			});

			$.MTAppCustomize({
				basename: 'tags',
				hint: '',
				show_field:0
			});
			$.MTAppCustomize({
				basename: 'keywords',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				show_field:1
			});

			//画像のテキスト書き換え
			$("#assets-field .widget-header h2 span").html("画像<br /><span class=\"annotation\">追加→新規ファイルのアップロード→【ファイルの選択】又は【参照】→画像を選択して下さい→開く→アップロード</span>");

			//カテゴリで表示切り替え
			$.MTAppInCats({
				categories: '1',
				code      : function(){
					//ここの中には普通にjsが書ける
					$.MTAppCustomize({
						basename: 'title',
						label: 'newsのタイトル',
						show_field:1
					});
					$.MTAppCustomize({
						basename: 'body',
						label: 'newsの内容',
						show_field:1
					});
					$.MTAppCustomize({
						basename: 'more',
						show_field:1
					});
					$.MTAppCustomize({
						basename: 'assets',
						label: 'newsの画像',
						show_field:1
					});
					$.MTAppCustomize({
						basename: 'keywords',
						show_field:0
					});
					$.MTAppCustomize({
						basename: 'excerpt',
						show_field:0
					});
				}
			});

			$.MTAppInCats({
				categories: '2,3',
				code      : function(){
					//ここの中には普通にjsが書ける
					$.MTAppCustomize({
						basename: 'title',
						label: 'メニューのカテゴリ(分類)名',
						hint: '※お食事メニューなど',
						show_field:1
					});
					$.MTAppCustomize({
						basename: 'body',
						show_field:0
					});
					$.MTAppCustomize({
						basename: 'more',
						show_field:0
					});
					$.MTAppCustomize({
						basename: 'assets',
						show_field:0
					});
					$.MTAppCustomize({
						basename: 'keywords',
						show_field:0
					});
					$.MTAppCustomize({
						basename: 'excerpt',
						label: '料理メニュー',
						show_field:1
					});

					$.MTAppsetImageviewer({
						url:'/mt/plugins/MTAppjQueryPlus/mtappjqueryplus.cgi',
						square: '0'
					});
				}
			});

			//カテゴリー一覧をタイトルの下に移動
			//$("#edit-entry #entry-category-widget").insertAfter("#title-field");

			//表示オプションを隠す
			$("#display-options").hide();
		}
		break;
	}
*/

/*
		//商品の更新
		case 3:
		//ブログ記事投稿画面で使えるマルチアップローダー
		//$.MTAppEnableUploadify();

		if($("body").is("#edit-entry")){
			//本文の高さを調整する（入力内容を制限したい時に）
			$("#edit-entry #editor-content-textarea").css("height","200px").parent().css("height","205px");
			//テキストフォーマットを隠す
			$("#field-convert_breaks").hide();
			$.MTAppFieldSort({
				sort: 'title,assets,keywords,input01,excerpt',
				insertID: 'sortable'
			});

			//表示オプションを隠す
			$("#display-options").hide();

			//ブログの各画面にアラートを表示する、投稿画面の注釈とかに使用する
			$.MTAppMsg({
				msg: 'まずは、商品のカテゴリを選択します。<br />この商品は選択カテゴリのページに表示されます。',
				type: 'info'
			});

			//ここの中には普通にjsが書ける
			$.MTAppCustomize({
				basename: 'title',
				label: '商品名',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'body',
				label: '商品の説明',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'more',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'assets',
				label: '商品画像（3枚まで）',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'keywords',
				label: '価格（￥は自動で付きます／半角入力）',
				hint: '',
				show_field:1
			});
			$.MTAppCustomize({
				basename: 'excerpt',
				label: '商品の詳細',
				show_field:1
			});
			$("#excerpt").MTAppTableConverter({
				colcnt:2,
				type:'textarea',
				thead:'<tr><th>項目名</th><th>内容</th><th style="width:3em;"></th></tr>'
			});
			$.MTAppCustomize({
				basename: 'itemsize',
				label: '商品のサイズ',
				show_field:1
			});
			$.MTAppMultiCheckbox({
				 basename: 'input01',
				 label:    'S,M,L,XL',
				 custom:   0,
				 debug:    0
			});

			//カテゴリー一覧をタイトルの下に移動
			$("#edit-entry #entry-category-widget").insertAfter("#title-field");
		}
		break;
*/

