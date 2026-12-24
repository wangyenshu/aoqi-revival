// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.data
{
   import mmo.common.user.UserInfo;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.user.IUserNameManager;
   import mmo.npcservice.util.ReplacePattern;
   import mmo.region.Translator;
   
   public class TalkInfoBase
   {
      
      private var _startId:int;
      
      private var _taskKey:String;
      
      private var _action:String;
      
      private var _actionX:String;
      
      private var _str:String;
      
      private var _talkKey:String;
      
      private var _movieKey:String;
      
      private var _comicKey:String;
      
      private var _taskTipsKey:String;
      
      private var _loadSceneKey:String;
      
      private var _voiceKey:String;
      
      protected var _xml:XML;
      
      public function TalkInfoBase(param1:XML)
      {
         super();
         this._startId = param1.@starterId == undefined ? -1 : int(param1.@starterId);
         this._taskKey = param1.@taskKey == undefined ? null : param1.@taskKey;
         this._action = param1.@action == undefined ? null : param1.@action;
         this._actionX = param1.@actionX == undefined ? null : param1.@actionX;
         this._str = param1.@str == undefined ? null : param1.@str;
         this._talkKey = param1.@talk == undefined ? null : param1.@talk;
         this._movieKey = param1.@movie == undefined ? null : param1.@movie;
         this._comicKey = param1.@comic == undefined ? null : param1.@comic;
         this._taskTipsKey = param1.@taskTips == undefined ? null : param1.@taskTips;
         this._loadSceneKey = param1.@loadScene == undefined ? null : param1.@loadScene;
         this._voiceKey = param1.@voice == undefined ? null : param1.@voice;
         this._xml = param1;
         this.replacePlayerName();
      }
      
      public function toString() : String
      {
         return "str:" + this._str + " startId:" + this._startId + " taskKey:" + this._taskKey + " action:“" + this._action + "”";
      }
      
      private function replacePlayerName() : void
      {
         var _loc1_:String = null;
         if(this._str == null)
         {
            return;
         }
         var _loc2_:IUserNameManager = ServiceContainer.instance.getService("UserNameManager") as IUserNameManager;
         _loc1_ = _loc2_.getNickName(UserInfo.userName);
         _loc1_ = "<font color=\'#66CC00\'>" + _loc1_ + "</font>";
         this._str = Translator.translate(this._str);
         this._str = this._str.replace(ReplacePattern.USERNAME,_loc1_);
      }
      
      public function get startId() : int
      {
         return this._startId;
      }
      
      public function get taskKey() : String
      {
         return this._taskKey;
      }
      
      public function get action() : String
      {
         return this._action;
      }
      
      public function get actionX() : String
      {
         return this._actionX;
      }
      
      public function get str() : String
      {
         return this._str;
      }
      
      public function get talkKey() : String
      {
         return this._talkKey;
      }
      
      public function get movieKey() : String
      {
         return this._movieKey;
      }
      
      public function get comicKey() : String
      {
         return this._comicKey;
      }
      
      public function get taskTipsKey() : String
      {
         return this._taskTipsKey;
      }
      
      public function get loadSceneKey() : String
      {
         return this._loadSceneKey;
      }
      
      public function get voiceKey() : String
      {
         return this._voiceKey;
      }
   }
}

