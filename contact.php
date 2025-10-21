<!DOCTYPE html>
<html lang="ja">
<head>
    <meta http-equiv="Content-Type" content="text/html; charset=utf-8">
    <meta http-equiv="X-UA-Compatible" content="IE=edge">
    <meta name="viewport" content="width=1280, maximum-scale=1.0, user-scalable=yes">
    <meta name="format-detection" content="telephone=no">
    <title>お問い合わせ｜茨城県産から産地直送！桃太郎トマトは【菅谷農園】</title>
    
    <link href="/css/style.css" rel="stylesheet" type="text/css">
    <link href="/css/contact.css" rel="stylesheet" type="text/css">
    <link href="mailform/mfp.statics/mailformpro.css" rel="stylesheet">
</head>
<body>
<h1 class="seotext">お問い合わせ<span>｜茨城県でトマトなら【菅谷農園】の桃太郎トマトをどうぞ。産地直送の新鮮な野菜をお届けします。</span></h1>
<div id="wrap">
    <header id="header">
        <div class="box">
            <div class="logo wink">
                <a href="https://www.sugaya-tomato.com/"><img src="/image/logo.png" alt="菅谷農園"></a>
            </div>
        </div>
    </header>
    
    <div class="mainimg">

        <h2>お問い合わせ</h2>

    </div>
    
    <nav class="gnav">
        <ul class="nav">
            <li class="off"><a href="https://www.sugaya-tomato.com/">TOP</a></li>
            <li class="off"><a href="/concept.php">桃太郎トマトへのこだわり</a></li>
            <li class="accordion off">
                <span>商品一覧</span>
<?php include ($_SERVER['DOCUMENT_ROOT'].'/include/item_cat.php'); ?>
            </li>
            <li class="off"><a href="/voice.php">お客様の声</a></li>
            <li class="off"><a href="/faq.php">よくある質問</a></li>
            <li class="off"><a href="/info.php">農園案内</a></li>
            <li class="on"><a href="/contact.php">お問い合わせ</a></li>
        </ul>
    </nav>
    
    <div id="main" class="main">
<ol class="bread">
<li><a href="https://www.sugaya-tomato.com/">TOP</a></li>
<li>お問い合わせ</li>
</ol>

        
        <section id="mail" class="section section-mail anchor-point">
            <h3 class="headding"><span>メールでのお問い合わせはこちら</span></h3>
            <p class="contact-text">
                メール受付確認のため、メール送信後に自動受信確認メールをお送りいたします。メールを送信されてからしばらくしても受信確認メールが届かない場合は、お手数ですがお電話（<span class="contact-text__tel">090-1260-8239</span>）にてその旨をお問い合わせください。<span class="contact-text__red"><span>※</span>は必須項目です</span>
            </p>
            <div id="mailform">
                <form id="mailformpro">
                    <table class="table">
                        <tr>
                            <th>お問い合わせの種類<span class="req">※</span></th>
                            <td class="radiobtn">
                                <div class="column">
                                    <div class="custom-control">
                                        <input class="custom-control__radio" id="radio01" type="radio" name="お問い合わせの種類" value="お問い合わせ" required>
                                        <label class="custom-control__label" for="radio01">お問い合わせ</label>
                                    </div>
                                    <div class="custom-control">
                                        <input class="custom-control__radio" id="radio02" type="radio" name="お問い合わせの種類" value="ご注文" required>
                                        <label class="custom-control__label" for="radio02">ご注文</label>
                                    </div>
                                </div>
                                <div id="errormsg_お問い合わせの種類" class="mfp_err"></div>
                            </td>
                        </tr>
                        <tr class="row01">
                            <th>注文内容<span class="att">一度に商品を5種類ご注文いただけます</span></th>
                            <td>
<?php
##詳細ページからのデータ受け渡し##
if(htmlspecialchars($_POST["SendMode"], ENT_QUOTES, 'UTF-8')=="check_item"){
	session_start();
	$item_name = htmlspecialchars($_SESSION['item_name']);
	echo '<span class="post-hidden">'. $item_name .'</span>';
	//フォーム画面の処理　初期化
	$_POST = array();
	$_SESSION = array();
}
?>
                                <input type="text" name="ご注文商品1種類目" class="prmt_val middle">
<?php include ($_SERVER['DOCUMENT_ROOT'].'/include/item_form_link.php'); ?>
                                <div class="select">
                                    <span class="example03">個数</span>
                                    <select name="ご注文商品1種類目：個数">
                                        <option value="" selected="selected"></option>
                                        <option value="1">1</option>
                                        <option value="2">2</option>
                                        <option value="3">3</option>
                                        <option value="4">4</option>
                                        <option value="5">5</option>
                                        <option value="6">6</option>
                                        <option value="7">7</option>
                                        <option value="8">8</option>
                                        <option value="9">9</option>
                                        <option value="10">10</option>
                                    </select>
                                </div>
                                <input type="text" name="ご注文商品2種類目" class="prmt_val middle">
<?php include ($_SERVER['DOCUMENT_ROOT'].'/include/item_form_link.php'); ?>
                                <div class="select">
                                    <span class="example03">個数</span>
                                    <select name="ご注文商品2種類目：個数">
                                        <option value="" selected="selected"></option>
                                        <option value="1">1</option>
                                        <option value="2">2</option>
                                        <option value="3">3</option>
                                        <option value="4">4</option>
                                        <option value="5">5</option>
                                        <option value="6">6</option>
                                        <option value="7">7</option>
                                        <option value="8">8</option>
                                        <option value="9">9</option>
                                        <option value="10">10</option>
                                    </select>
                                </div>
                                <input type="text" name="ご注文商品3種類目" class="prmt_val middle">
<?php include ($_SERVER['DOCUMENT_ROOT'].'/include/item_form_link.php'); ?>
                                <div class="select">
                                    <span class="example03">個数</span>
                                    <select name="ご注文商品3種類目：個数">
                                        <option value="" selected="selected"></option>
                                        <option value="1">1</option>
                                        <option value="2">2</option>
                                        <option value="3">3</option>
                                        <option value="4">4</option>
                                        <option value="5">5</option>
                                        <option value="6">6</option>
                                        <option value="7">7</option>
                                        <option value="8">8</option>
                                        <option value="9">9</option>
                                        <option value="10">10</option>
                                    </select>
                                </div>
                                <input type="text" name="ご注文商品4種類目" class="prmt_val middle">
<?php include ($_SERVER['DOCUMENT_ROOT'].'/include/item_form_link.php'); ?>
                                <div class="select">
                                    <span class="example03">個数</span>
                                    <select name="ご注文商品4種類目：個数">
                                        <option value="" selected="selected"></option>
                                        <option value="1">1</option>
                                        <option value="2">2</option>
                                        <option value="3">3</option>
                                        <option value="4">4</option>
                                        <option value="5">5</option>
                                        <option value="6">6</option>
                                        <option value="7">7</option>
                                        <option value="8">8</option>
                                        <option value="9">9</option>
                                        <option value="10">10</option>
                                    </select>
                                </div>
                                <input type="text" name="ご注文商品5種類目" class="prmt_val middle">
<?php include ($_SERVER['DOCUMENT_ROOT'].'/include/item_form_link.php'); ?>
                                <div class="select">
                                    <span class="example03">個数</span>
                                    <select name="ご注文商品5種類目：個数">
                                        <option value="" selected="selected"></option>
                                        <option value="1">1</option>
                                        <option value="2">2</option>
                                        <option value="3">3</option>
                                        <option value="4">4</option>
                                        <option value="5">5</option>
                                        <option value="6">6</option>
                                        <option value="7">7</option>
                                        <option value="8">8</option>
                                        <option value="9">9</option>
                                        <option value="10">10</option>
                                    </select>
                                </div>
                            </td>
                        </tr>
                        <tr>
                            <th>お名前<span class="req">※</span></th>
                            <td>
                                <span class="example02">例）山田 華子</span>
                                <input type="text" name="お名前" required>
                            </td>
                        </tr>
                        <tr>
                            <th>お名前（ふりがな）<span class="req">※</span></th>
                            <td>
                                <span class="example02">例）やまだ はなこ</span>
                                <input type="text" name="お名前（ふりがな）" required>
                            </td>
                        </tr>
                        <tr>
                            <th>E-mail<span class="req">※</span></th>
                            <td>
                                <span class="example02">例）sample@example.jp</span>
                                <input type="text" name="email" required data-type="email">
                            </td>
                        </tr>
                        <tr>
                            <th>電話番号</th>
                            <td>
                                <span class="example02">例）0000-00-0000</span>
                                <input type="text" name="電話番号" class="middle">
                            </td>
                        </tr>
                        <tr class="row01">
                            <th>ご意見・ご質問</th>
                            <td class="none">
                                <textarea name="ご意見・ご質問"></textarea>
                            </td>
                        </tr>
                        <tr class="row02">
                            <th>お問い合わせ内容<span class="req">※</span></th>
                            <td class="none">
                                <textarea name="お問い合わせ内容" required></textarea>
                            </td>
                        </tr>
                    </table>
                    <p class="submit">
                        <button type="submit"><img src="/image/submit_off.jpg" alt="送信"></button>
                    </p>
                </form>
            </div>
        </section>
        
        <section class="section privacy">
            <h3 class="subtitle">プライバシーポリシー</h3>
            <div class="box">

                <p class="text">お客様個人に関する情報（以下「個人情報」といいます）を適切に保護することを社会的責務と考え、下記の方針に基づき、その保護を徹底してまいります。</p>
                <ul class="policy">
                    <li>お客様の個人情報を取得させていただく場合は、利用目的をできる限り特定するとともに、適法かつ公正な手段で必要な範囲の個人情報を取得させていただきます。</li>
                    <li>
                        お客様からお預かりした個人情報の利用目的は以下のとおりです。
                        <ul class="list">
                            <li>商品やサービス内容の確認</li>
                            <li>商品等の発送</li>
                            <li>新着情報や新商品等の広告・宣伝等</li>
                            <li>お問い合わせへの返事、ご連絡等</li>
                        </ul>
                    </li>
                    <li>お客様より取得させていただいた個人情報は適切に管理し、法律に基づき必要と判断される場合を除き、お客様の同意を得た第三者以外への提供、開示等一切いたしません。</li>
                    <li>お客様よりお預かりした個人情報の安全管理は合理的、組織的、物理的、技術的施策を講じるとともに、関連法令に準じた適切な取り扱いを行うことで個人情報への不正な侵入、紛失、改ざん、漏えい等の危険防止に努めます。
                    </li>
                    <li>個人情報について、開示・訂正・利用停止・削除などの要求がある場合には、本人からの要求であることが確認できた場合に限り、法令に従って対応します。</li>
                </ul>

            </div>
        </section>
</div>
    
    <footer class="footer">
        <div class="f_box">
            <p class="logo"><img src="/image/f_logo.jpg" alt="菅谷農園"></p>
            <div class="info">
                <p class="text">茨城県で桃太郎トマトをお探しなら【菅谷農園】へ。新鮮な野菜を産地直送でお届けします。</p>
                <p class="time">【定休日】土曜・日曜<br>
                    【TEL / FAX】<span>090-1260-8239</span> / 0291-39-7494<br>
                    【電話受付時間】8：30～17：00　※営業電話お断りしております</p>
            </div>
        </div>
        <p class="pagetop"><a href="#header"><img src="/image/pagetop.png" alt="PAGE TOP"></a></p>
        <ul class="fnav">
            <li><a href="https://www.sugaya-tomato.com/">TOP</a></li>
            <li><a href="/concept.php">桃太郎トマトへのこだわり</a></li>
            <li><a href="/voice.php">お客様の声</a></li>
            <li><a href="/faq.php">よくある質問</a></li>
            <li><a href="/info.php">農園案内</a></li>
            <li><a href="/contact.php">お問い合わせ</a></li>
        </ul>
        <small class="copyright">Copyright &copy; 菅谷農園. All Rights Reserved.</small>
    </footer>
    
    <div class="rightbar">
        <p class="rightbar-item01"><a href="/contact.php#mail"><img src="/image/rightbar01.png" alt="ご注文・お問い合わせ"></a></p>
        <p class="rightbar-item02"><a href="https://www.instagram.com/sugayafarm/" target="_blank"><img src="/image/rightbar02.png" alt="インスタグラム"></a></p>
    </div>
</div>
<script src="/js/common.js"></script>
<script id="mfpjs" src="mailform/mailformpro/mailformpro.cgi"></script>
<script src="/js/function.js"></script>
<!-- Global site tag (gtag.js) - Google Analytics -->
<script async src="https://www.googletagmanager.com/gtag/js?id=UA-143087292-13"></script>
<script>
  window.dataLayer = window.dataLayer || [];
  function gtag(){dataLayer.push(arguments);}
  gtag('js', new Date());

  gtag('config', 'UA-143087292-13');
</script>

</body>
</html>