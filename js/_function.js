/*

Last UpDate 2017-12

*/

$(function(){
	//現在居るファイル名
	var currentFile = location.href.split('/').pop();

	//ua取得
	var ua = navigator.userAgent;

	// machHeight: 必要ならセレクタを変数に指定
	function matchFnc() {
		var $matchItem = $('.match')
		$matchItem.matchHeight();
	}
	$(window).on('load', matchFnc);

	// colorbox
	try {
		$('.colorbox a').colorbox({
			maxWidth:'80%',
			maxHeight:'80%',
			opacity: 0.7,
			loop: false,
			returnFocus: false,
			onOpen: function() {
				var imgGroup = $(this).attr('rel');
				rel: imgGroup
			}
		});
		// ブログ用
		$('.blog .detail .text').find('img').parent('a').colorbox({
			maxWidth:'80%',
			maxHeight:'80%',
			opacity: 0.7,
			returnFocus: false
		});
		// 営業日カレンダー用
		$('.calendar').colorbox({
			inline: true,
			maxWidth: '80%',
			maxHeight: '80%',
			returnFocus: false
		});
	} catch(e) {}

	// smoothScroll
	$( window ).on( 'load', function() {
		$('a[href*="#"]').not('.calendar').SmoothScroll({
			duration : 800,
			easing : 'easeOutQuint'
		});
	});

	// slick
	try {
		$('.slick').slick({
			speed: 500,
			slidesToShow: 3,
			centerPadding: 0
		});
	} catch(e) {}

	//スマホの電話番号処理
	try {
		if (ua.indexOf('iPhone') > 0 || (ua.indexOf('Android') > 0 && ua.indexOf('Mobile') > 0) || ua.indexOf('Windows Phone') > 0) {
			var telnum = $('#header img.tellink').attr('title');
			if (telnum) {
				telnum = telnum.replace(/-/g, '');
				$('img.tellink').wrap('<a href="tel:' + telnum + '">');
			}
			$('span.tellink').each(function() {
				var textTel = $(this).text().replace(/-/g, '');
				$(this).wrap('<a href="tel:' + textTel + '">');
			});
		} else {
			$('img.tellink').removeAttr('title');
		}
	} catch (e) {}

	// Datepicker
	try{
		$('.datepicker').datepicker({
			numberOfMonths: 2,			//表示月数
			showMonthAfterYear: true,	//年と月の表示順
			showButtonPanel: true,		//ボタンの表示
			minDate: 0,					//選択制御
			dateFormat: 'yy年mm月dd日'
		});
	} catch (e) {}

	// rollover
	$('a img').each(function(){
		var imgSrc = $(this).attr('src');
		//画像がonの時notクラスを付ける
		if(imgSrc.match(/(.*)_on(\..*)/)){
			$(this).attr('class','not');
		}
		// smartRollover
		if(imgSrc.match(/(.*)_off(\..*)/)){
			var repSrc = RegExp.$1+'_on'+RegExp.$2;
			$('<img />').attr('src',repSrc);
			$(this).hover(function(){
				$(this).attr('src',repSrc);
				$(this).css({opacity: '1',filter: 'alpha(opacity=100)'});
			},function(){
				$(this).attr('src',imgSrc);
			});
		// ロールオーバーが無い場合は、透明度80%
		}else if(!$(this).hasClass('not')){
			$(this).hover(function(){
					$(this).css({
						opacity: '0.8',
						filter: 'alpha(opacity=80)'
					});
			},function(){
					$(this).css({
						opacity: '1',
						filter: 'alpha(opacity=100)'
					});
			});
		}
	});

	// 関数一覧：不要ならコメントアウト
	$(window).on('load', navFixed);
	accordion();
	// accordionClick();
	cartRollover();
	mailRollover();
	mailSelect();
	faqAccordion();
	// pageTop();
	rightBar01();
    rightBar02();
	mtCalendar();

});

function look(image){ document.war.src=image; }

function popup(url){ window.open(url,'subwin','width=800,height=800,scrollbars=yes'); }

// 固定ナビ
function navFixed() {
	var ua = navigator.userAgent;
	if (!(ua.indexOf('iPhone') > 0 || (ua.indexOf('Android') > 0 && ua.indexOf('Mobile') > 0) || ua.indexOf('Windows Phone') > 0)) {
		$('.gnav .nav').waypoint({
			handler: function(direction) {
				if (direction == 'down') {
					$('.gnav .nav').addClass('fixed');
				} else if (direction == 'up') {
					$('.gnav .nav').removeClass('fixed');
				}
			}
		});
	}
}

// アコーディオンメニュー(ホバー)
function accordion() {
	// 画像がonの時notクラスを付ける
	$('.accordion img').each(function(){
		var imgSrc = $(this).attr('src');
		if(imgSrc.match(/(.*)_on(\..*)/)){
			$(this).attr('class','not');
		}
	});
	$('.nav .accordion').hover(function() { // over
		$('.category:not(:animated)',this).slideDown(350,'swing');
		if($(this).find('img').length) {
			if(!$('img',this).hasClass('not')){
				$('img',this).eq(0).attr('src',$('img',this).attr('src').replace(/^(.+)_off(\.[a-z]+)$/, '$1_on$2'));
			}
		}
	}, function() { //out
		$('.category:visible',this).slideUp(350,'swing');
		if($(this).find('img').length) {
			if(!$('img',this).hasClass('not')){
				$('img',this).eq(0).attr('src',$('img',this).attr('src').replace(/^(.+)_on(\.[a-z]+)$/, '$1_off$2'));
			}
		}
	});
	$('.nav .accordion li').hover(function() { // over
		$('.secondary:not(:animated)',this).slideDown(350,'swing');
		$(this).addClass('on');
	}, function() { //out
		$('.secondary:visible',this).slideUp(350,'swing');
		$(this).removeClass('on');
	});
}

// アコーディオンメニュー(クリック)
function accordionClick() {
	$('.nav .accordion > span').on('click', function() {
		if($(this).next().is('.category')) {
			var $category = $(this).next('.category'),
				height = $category.height(),
				textHeight = $category.get(0).scrollHeight + 'px';
			$(this).parent('.article').toggleClass('on');
			if(height == 0) {
				$category.css('height', textHeight);
			} else {
				$category.css('height', 0);
			}
		}
	});
}

//カートボタンのロールオーバー
function cartRollover() {
	$('ul.cart-btn li.submit input, ul.cart-option li.view input, ul.cart-option li.guide img').hover(function(){
		$(this).attr('src',$(this).attr('src').replace(/^(.*)_off.(.*)$/,'$1_on.$2'));
	},function(){
		$(this).attr('src',$(this).attr('src').replace(/^(.*)_on.(.*)$/,'$1_off.$2'));
	});
}

// メールフォーム送信ボタンのロールオーバー
function mailRollover() {
	$('form p.submit button').hover(function(){
		$(this).children().attr('src',$(this).children().attr('src').replace(/^(.*)_off.(.*)$/,'$1_on.$2'));
	},function(){
		$(this).children().attr('src',$(this).children().attr('src').replace(/^(.*)_on.(.*)$/,'$1_off.$2'));
	});
}

// メールフォームの項目表示/非表示
/*
function mailSelect() {
	$('.radiobtn label').on('click', function() {
		var value = $(this).prev('input').val(),
			$row01 = $('.row01');
		if((value == 'ご予約') || (value == 'お申込み')) {
			$row01.show();
			$row01.find('input, select').removeAttr('disabled');
		} else {
			$row01.hide();
			$row01.find('input, select').attr('disabled', 'disabled');
		}
	});
}
*/
function formShow($row){ //引数に表示したい項目のclass
	$($row).each(function() {
		$(this).show();
		$(this).find('input, select, textarea').prop("disabled", false);
	});
}
function formHide($row){ //引数に非表示にしたい項目のclass
	$($row).each(function() {
		$(this).hide();
		$(this).find('input, select, textarea').prop("disabled", true);
	});
}
function mailSelect(){
	var chked = $('.radiobtn input[type="radio"]:checked').val(); //チェックされた項目
	switch (chked){ //それぞれの処理
		case 'お問い合わせ':
            formHide('.row01');
            formShow('.row02');
		break;
		case 'ご注文':
            formShow('.row01');
            formHide('.row02');
		break;
	}
}
$('.radiobtn input[type="radio"]').change(function(){ //ラジオボタンがクリックされたら実行
	mailSelect();
});

// よくある質問のアコーディオン
function faqAccordion() {
	var $title = $('.faq02 .title');
	$title.on('click', function() {
		if($(this).next().is('.text')) {
			var $text = $(this).next('.text'),
				height = $text.height(),
				textHeight = $text.get(0).scrollHeight + 'px';
			$(this).parent('.article').toggleClass('on');
			if(height == 0) {
				$text.css('height', textHeight);
			} else {
				$text.css('height', 0);
			}
		}
	});
}
//
// function pageTop() {
// 	var $elm = $('.pagetop'),
// 		$footer = $('.footer'),
// 		elmBottom = parseInt($elm.css('bottom'));
// 	$(window).on('scroll', function () {
// 		var scroll_top = $(document).scrollTop(),
// 			footerHeight = $footer.outerHeight(),
// 			footerTop = $footer.offset().top,
// 			footerPos = footerTop - $(window).height(),
// 			bottom = (footerHeight + elmBottom) + 'px';
// 		/* スクロールしたら出現 */
// 		if (scroll_top >= 300) {
// 			$elm.addClass('on');
// 		} else {
// 			$elm.removeClass('on');
// 		}
// 		/* フッター手前でストップ */
// 		if($(window).scrollTop() > footerPos){
// 			$elm.addClass('stop').css('bottom', bottom);
// 		}else{
// 			$elm.removeClass('stop').css('bottom', elmBottom);
// 		}
// 	});
// }

function rightBar01() {
	$(window).on('scroll', function () {
		var scroll_top = $(document).scrollTop();
		if (scroll_top >= 300) {
			$('.rightbar01').addClass('on');
		} else {
			$(".rightbar01").removeClass('on');
		}
	});
}

function rightBar02() {
    $(window).on('scroll', function () {
        var scroll_top = $(document).scrollTop();
        if (scroll_top >= 300) {
            $('.rightbar02').addClass('on');
        } else {
            $(".rightbar02").removeClass('on');
        }
    });
}
// 営業日カレンダー
function mtCalendar() {
	// 土日の色の変更
	$('.calendar table td').filter(function(i){
		if(i % 7 == 0) return this;
	}).addClass('sun');
	$('.calendar table td').filter(function(i){
		if(i % 7 == 6) return this;
	}).addClass('sat');
	// MTCalenderの装飾
	if($('div').is('#calendar')){
		$('#calendar table').each(function(){
			var keyDays = {};
			keyDays.holiday = $(this).next().val().split(',');
			$('td',this).each(function(){
				var self = $(this);
				var day = self.text();
				$.each(keyDays,function(key,ary){
					$.each(ary,function(i,val){
						if(day == val){
							switch(key){
								case 'holiday':
								self.addClass('holiday');
								break;
							}
						}
					});
				});
			});
		});
	}
}