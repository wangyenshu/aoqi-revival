// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.talkable.command
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import mmo.common.DisplayUtil;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class ShowFaceCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      private const faceScale:Number = 1.2;
      
      public function ShowFaceCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:Sprite = param1["container"] as Sprite;
         var _loc3_:Sprite = param1["player"] as Sprite;
         var _loc4_:Sprite = param1["face"] as Sprite;
         this.scale(_loc4_);
         if(_loc4_ == null)
         {
            fail(param1);
            return;
         }
         _loc2_.addChild(_loc4_);
         var _loc5_:Sprite = _loc2_.getChildByName("mcborder") as Sprite;
         _loc5_.width = 55;
         _loc5_.height = 64;
         _loc5_.y -= _loc5_.height / 2 + 5;
         _loc5_.x += 22;
         _loc4_.x = _loc5_.width / 2 + _loc5_.x;
         _loc4_.y = _loc5_.height / 2 + _loc5_.y - 6;
         _loc2_.x = 0;
         _loc2_.y = -75;
         _loc3_.addChild(_loc2_);
         MovieClip(_loc4_).gotoAndPlay(1);
         succeed(param1);
         this._content = null;
      }
      
      private function scale(param1:DisplayObject) : void
      {
         param1.scaleX = this.faceScale;
         param1.scaleY = this.faceScale;
      }
      
      override public function cancel() : void
      {
         var _loc1_:Sprite = this._content["container"] as Sprite;
         var _loc2_:Sprite = this._content["player"] as Sprite;
         if(_loc2_.contains(_loc1_))
         {
            DisplayUtil.stopAndRemove(_loc1_);
         }
         this._content = null;
         super.cancel();
      }
   }
}

