extends Node
## 리워드/배너 광고 관리.
## - 웹(itch/CrazyGames) 빌드: CrazyGames SDK v3 가 있으면 실제 리워드 광고 호출.
##   HTML 셸에 <script src="https://sdk.crazygames.com/crazygames-sdk-v3.js"> + SDK.init 필요.
## - 데스크톱/에디터/SDK 없음: 시뮬레이션(즉시 보상)으로 폴백.

signal rewarded_ad_finished(success: bool, decor_id: String)

var _pending_decor_id := ""
var _pending_callback: Callable = Callable()
var _ad_busy := false
var _web_cb: JavaScriptObject = null


func should_show_banner() -> bool:
	return not SaveManager.is_ambient_mode() and SaveManager.are_ads_enabled()


func show_rewarded_ad(decor_id: String = "", callback: Callable = Callable()) -> void:
	if _ad_busy:
		return
	_ad_busy = true
	_pending_decor_id = decor_id
	_pending_callback = callback
	if _has_crazygames_sdk():
		_show_web_rewarded_ad()
	else:
		_simulate_rewarded_ad()


## CrazyGames SDK(리워드 광고) 사용 가능 여부
func _has_crazygames_sdk() -> bool:
	if not OS.has_feature("web"):
		return false
	var r = JavaScriptBridge.eval("(typeof window.CrazyGames !== 'undefined' && window.CrazyGames.SDK && window.CrazyGames.SDK.ad) ? 1 : 0", true)
	return int(r) == 1 if r != null else false


func _show_web_rewarded_ad() -> void:
	if _web_cb == null:
		_web_cb = JavaScriptBridge.create_callback(_on_web_ad_result)
	var window := JavaScriptBridge.get_interface("window")
	window.__lofiOnAd = _web_cb   # JS 콜백 → GDScript
	JavaScriptBridge.eval("""
		try {
			window.CrazyGames.SDK.ad.requestAd('rewarded', {
				adFinished: function(){ window.__lofiOnAd(true); },
				adError:    function(){ window.__lofiOnAd(false); }
			});
		} catch(e){ window.__lofiOnAd(false); }
	""", true)


func _on_web_ad_result(args: Array) -> void:
	var success := bool(args[0]) if args.size() > 0 else false
	_finish_rewarded_ad(success)


func _simulate_rewarded_ad() -> void:
	await get_tree().create_timer(0.35).timeout
	_finish_rewarded_ad(true)


## 실제/시뮬 공통 마무리 — 성공 시 보상 지급 + 콜백
func _finish_rewarded_ad(success: bool) -> void:
	var decor_id := _pending_decor_id
	var cb := _pending_callback
	if success and decor_id != "":
		SaveManager.unlock_reward_decor(decor_id)
	rewarded_ad_finished.emit(success, decor_id)
	if cb.is_valid():
		cb.call(success)
	_pending_decor_id = ""
	_pending_callback = Callable()
	_ad_busy = false
