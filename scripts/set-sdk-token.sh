#!/bin/bash
# macOS: クリップボードの SDK トークンを端末に登録し、BLE ペアリング受付を開始する。
# トークンは画面にもプロセス引数にも出さない。
set -u
RECEIVER="am broadcast --include-stopped-packages -n jp.nuits.echomuse/.service.AdminCommandReceiver -a jp.nuits.echomuse"

token=$(pbpaste | tr -d '[:space:]')
if ! [[ $token =~ ^mgst_[A-Za-z0-9_-]{43}$ ]]; then
    echo "登録失敗: クリップボードの内容が SDK トークンの形式ではありません（${#token}文字）"
    exit 1
fi
if [[ $(adb get-state 2>/dev/null) != device ]]; then
    echo "登録失敗: adb で端末が見つかりません"
    exit 1
fi

out=$(printf "%s.ACTION_SET_TOKEN --es token '%s'\n" "$RECEIVER" "$token" | adb shell 2>&1)
unset token
if [[ $out != *"result=0"* ]]; then
    echo "登録失敗: 端末がトークンを受け付けませんでした"
    exit 1
fi
echo "登録OK"

# 受付中のセッションは古いトークンを保持しているため、必ず開き直す。
adb shell "$RECEIVER.ACTION_START_PAIRING" </dev/null | tail -1
