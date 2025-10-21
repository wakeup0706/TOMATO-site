## 許可するURLのリストを改行区切りで
$config{'referercheck'} = <<'__URI__';
http://onecolumn.kensyo-dmain.com/mail_test.php
__URI__

$lang{'WarningRefererCheck'} = '送信元が確認できなかったため、メールを送信できませんでした。<br>We could not send mail because the sender could not be confirmed.';

1;