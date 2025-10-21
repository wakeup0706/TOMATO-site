<?php
class InstagramAPI{
	private $access_token;
	private $output_count;

	function __construct($token,$limit){
		$this->output_count = $limit;
		$this->access_token = $token;
	}

	private function get_api_data_curl($url)
	{
		$option = [
			CURLOPT_RETURNTRANSFER => true, //文字列として返す
			CURLOPT_TIMEOUT        => 3, // タイムアウト時間
		];

		$ch = curl_init($url);
		curl_setopt_array($ch, $option);

		$json    = curl_exec($ch);
		$info    = curl_getinfo($ch);
		$error_no = curl_errno($ch);

		// OK以外はエラーなので空白配列を返す
		if ($error_no !== CURLE_OK) {
			// 詳しくエラーハンドリングしたい場合はerror_noで確認
			// タイムアウトの場合はCURLE_OPERATION_TIMEDOUT
			return [];
		}

		// 200以外のステータスコードは失敗とみなし空配列を返す
		if ($info['http_code'] !== 200) {
			return [];
		}

		// 文字列から変換
		$json_array = json_decode($json, true);

		return $json_array;
	}

	public function get_user_data(){
		$user_api_url = 'https://api.instagram.com/v1/users/self/?access_token=' . $this->access_token;
		$tmp = $this->get_api_data_curl($user_api_url);
		$user_data = $tmp['data'];
		$prof_pic = $user_data['profile_picture'];
		$user_name = $user_data['username'];
		$full_name = $user_data['full_name'];
		$bio = $user_data['bio']; //プロフィール
		$bio = preg_replace('/\r\n|\r|\n/', '<br />', $bio); //改行コード変換
		$follows = $user_data['counts']['follows']; //フォロー数
		$followed = $user_data['counts']['followed_by']; //フォロワー数
		return array(
			'prof_pic' => $prof_pic,
			'user_name' => $user_name,
			'full_name' => $full_name,
			'bio' => $bio,
			'follows' => $follows,
			'followed' => $followed
		);
	}

	public function get_photo_data($type = 0){
		switch($type){
			case 1:
				$size = 'low_resolution';
				break;
			case 2:
				$size = 'standard_resolution';
				break;
			default:
				$size = 'thumbnail';
				break;
		}
		$photo_api_url = 'https://api.instagram.com/v1/users/self/media/recent?access_token=' . $this->access_token . "&count=".$this->output_count;
		$tmp = $this->get_api_data_curl($photo_api_url);
		$photo_data = $tmp['data'];
		$output_array = [];
		foreach ($photo_data as $photo) {
			$tmp = [];
			//初期化
			$hash_tag = '';
			foreach($photo['tags'] as $tag){
				$hash_tag = $hash_tag.'#'.$tag.' ';
			}
			$tmp['tag'] = $hash_tag;
			$tmp['img_url'] = $photo['images'][$size]['url'];
			$tmp['link'] = $photo['link'];
			array_push($output_array, $tmp);
		}
		return $output_array;
	}
}
?>

