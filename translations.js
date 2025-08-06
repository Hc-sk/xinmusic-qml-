// translations.js
.pragma library

// 定义所有翻译文本
var translations = {
    "zh": {
        "settings": "设置",
        "changeLanguage": "切换语言",
        "changeBackground": "切换背景图片",
        "selectImage": "请选择背景图片",
        "selectedImage": "已选择背景图片",
        "welcome": "欢迎使用",
        "goToSettings": "前往设置",
        "lastmusic": "上一首",
        "playmusic": "播放音乐",
        "playnextmusic": "下一首",
        "playmode": "播放模式",
        "showPlaylist": "导入歌曲歌词",
        "emptyPlaylist": "音乐列表为空！",
        "close": "关闭",
        "musicPlayer": "音乐播放器",
        "order_mode":"顺序播放",
        "rand_mode":"随机播放",
        "circle_mode":"单曲循环",
        "loadmusic":"加载音乐",
        "loadsong":"导入音乐",
        "loadlyric":"导入歌词",
        "close":"关闭"
    },
    "en": {
        "settings": "Settings",
        "changeLanguage": "Change Language",
        "changeBackground": "Change Background Image",
        "selectImage": "Please select background image",
        "selectedImage": "Selected background image",
        "welcome": "Welcome",
        "goToSettings": "Go to Settings",
        "lastmusic": "Previous",
        "playmusic": "Play Music",
        "playnextmusic": "Next",
        "playmode": "Play Mode",
        "showPlaylist": "LoadMusic",
        "emptyPlaylist": "Playlist is empty!",
        "close": "Close",
        "musicPlayer": "Music Player",
        "order_mode":"Sequential playback",
        "rand_mode":"Shuffle",
        "circle_mode":"Single loop",
        "loadmusic":"LoadMusic",
        "loadsong":"Load Song",
        "loadlyric":"Load Lyric",
        "close":"Close"
    }
};

// 翻译函数
function tr(lang, key) {
    if (translations[lang] && translations[lang][key]) {
        return translations[lang][key];
    }
    // 如果找不到对应语言的翻译，尝试返回英文
    if (lang !== "en" && translations["en"] && translations["en"][key]) {
        return translations["en"][key];
    }
    return key; // 如果都找不到，返回原始键
}
