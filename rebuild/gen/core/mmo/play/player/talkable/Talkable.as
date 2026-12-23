// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.talkable
{
   import flash.display.Sprite;
   import mmo.play.player.talkable.command.SayingCommand;
   import mmo.play.player.talkable.command.SmilingCommand;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneCommandEvent;
   
   public class Talkable implements ITalkable
   {
      
      private var _playerSprite:Sprite;
      
      private var _commandList:Array;
      
      private var _contentList:Array;
      
      public function Talkable(param1:Sprite)
      {
         super();
         this._playerSprite = param1;
      }
      
      public function say(param1:String, param2:Boolean = false) : void
      {
         var _loc3_:String = "play_res";
         var _loc4_:String = "mmo.play_res.scenetalk.TalkContainer";
         var _loc5_:Object = {};
         _loc5_["url"] = _loc3_;
         _loc5_["className"] = _loc4_;
         _loc5_["player"] = this._playerSprite;
         _loc5_["message"] = param1;
         _loc5_["useHtml"] = param2;
         this.pushCommand(SayingCommand,_loc5_);
      }
      
      public function smile(param1:int) : void
      {
         var _loc2_:String = "play_res";
         var _loc3_:String = "mmo.play_res.scenetalk.TalkContainer";
         var _loc4_:Object = {};
         _loc4_["url"] = _loc2_;
         _loc4_["className"] = _loc3_;
         _loc4_["player"] = this._playerSprite;
         _loc4_["faceId"] = param1;
         this.pushCommand(SmilingCommand,_loc4_);
      }
      
      public function dispose() : void
      {
         if(this._commandList != null)
         {
            (this._commandList[0] as ISceneCommand).cancel();
            this._commandList = null;
            this._contentList = null;
         }
         this._playerSprite = null;
      }
      
      private function pushCommand(param1:Class, param2:Object) : void
      {
         if(this._commandList == null)
         {
            this._commandList = [];
            this._contentList = [];
         }
         var _loc3_:ISceneCommand = new param1();
         this._commandList.push(_loc3_);
         this._contentList.push(param2);
         if(this._commandList.length == 1)
         {
            _loc3_.addEventListener(SceneCommandEvent.SUCCEED,this.onCommandSucceed,false,0,true);
            _loc3_.execute(param2);
         }
      }
      
      private function nextCommand() : void
      {
         var _loc1_:ISceneCommand = null;
         var _loc2_:Object = null;
         if(this._commandList.length > 0)
         {
            _loc1_ = this._commandList[0];
            _loc2_ = this._contentList[0];
            _loc1_.addEventListener(SceneCommandEvent.SUCCEED,this.onCommandSucceed,false,0,true);
            _loc1_.execute(_loc2_);
         }
         else
         {
            this._commandList = null;
            this._contentList = null;
         }
      }
      
      private function onCommandSucceed(param1:SceneCommandEvent) : void
      {
         this._commandList.shift();
         this._contentList.shift();
         this.nextCommand();
      }
   }
}

