import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// アプリのエントリーポイント
void main() => runApp(MemoApp());

// アプリ全体を構成するクラス（StatelessWidget）
// MaterialApp を返して、タイトルやホーム画面を設定する
class MemoApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'メモアプリ',
      home: MemoHome(), // ホーム画面として MemoHome を表示
    );
  }
}

// ホーム画面を表す StatefulWidget
// メモの追加・削除・編集など「状態が変わる」処理を扱う
class MemoHome extends StatefulWidget {
  @override
  _MemoHomeState createState() => _MemoHomeState();
}

// ホーム画面の状態を管理するクラス
// メモのリストを保持し、UI とデータのやり取りを行う
class _MemoHomeState extends State<MemoHome> {
  List<String> memos = []; // メモを保存するリスト

  @override
  void initState() {
    super.initState();
    _loadMemos(); // アプリ起動時に保存済みメモを読み込む
  }

  // 保存済みメモを SharedPreferences から読み込む関数
  void _loadMemos() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      memos = prefs.getStringList('memo_list') ?? [];
    });
  }

  // メモを SharedPreferences に保存する関数
  void _saveMemos() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('memo_list', memos);
  }

  // 新しいメモを追加する関数
  // ダイアログを表示して入力を受け取り、リストに追加して保存
  void _addMemo() async {
    final newMemo = await showDialog<String>(
      context: context,
      builder: (context) {
        String text = '';
        return AlertDialog(
          title: Text('新しいメモ'),
          content: TextField(
            onChanged: (value) => text = value,
            decoration: InputDecoration(hintText: 'メモを入力'),
          ),
          actions: [
            TextButton(
              child: Text('キャンセル'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: Text('保存'),
              onPressed: () => Navigator.pop(context, text),
            ),
          ],
        );
      },
    );

    if (newMemo != null && newMemo.isNotEmpty) {
      setState(() {
        memos.add(newMemo); // リストに追加
      });
      _saveMemos(); // 永続保存
    }
  }

  // 既存メモを編集する関数
  // ダイアログに既存の内容を表示し、修正後に保存
  void _editMemo(int index) async {
    String editedText = memos[index];
    final newMemo = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('メモを編集'),
          content: TextField(
            controller: TextEditingController(text: editedText),
            onChanged: (value) => editedText = value,
            decoration: InputDecoration(hintText: 'メモを修正'),
          ),
          actions: [
            TextButton(
              child: Text('キャンセル'),
              onPressed: () => Navigator.pop(context),
            ),
            ElevatedButton(
              child: Text('保存'),
              onPressed: () => Navigator.pop(context, editedText),
            ),
          ],
        );
      },
    );

    if (newMemo != null && newMemo.isNotEmpty) {
      setState(() {
        memos[index] = newMemo; // 指定したメモを更新
      });
      _saveMemos(); // 永続保存
    }
  }

  // メモを削除する関数
  void _deleteMemo(int index) {
    setState(() {
      memos.removeAt(index); // 指定したメモを削除
    });
    _saveMemos(); // 永続保存
  }

  // UI を構築する関数
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('メモアプリ')), // 上部バー
      body: ListView.builder(
        itemCount: memos.length, // メモの数だけリストを作成
        itemBuilder: (context, index) => ListTile(
          title: Text(memos[index]), // メモの内容を表示
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(Icons.edit, color: Colors.blue), // 編集アイコン
                onPressed: () => _editMemo(index),
              ),
              IconButton(
                icon: Icon(Icons.delete, color: Colors.red), // 削除アイコン
                onPressed: () => _deleteMemo(index),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add), // 追加ボタン
        onPressed: _addMemo,
      ),
    );
  }
}