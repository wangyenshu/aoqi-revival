// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.player.talkable.command
{
   import flash.display.Sprite;
   import flash.geom.Rectangle;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import mmo.common.DisplayUtil;
   import mmo.play.player.sceneplayer.Player;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class ShowUpCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      public function ShowUpCommand()
      {
         super();
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc10_:Rectangle = null;
         this._content = param1;
         var _loc2_:Sprite = param1["container"] as Sprite;
         var _loc3_:Sprite = param1["player"] as Sprite;
         var _loc4_:String = param1["message"] as String;
         var _loc5_:Boolean = Boolean(param1["useHtml"]);
         var _loc6_:TextField = _loc2_.getChildByName("txtcontent") as TextField;
         var _loc7_:int = _loc6_.height;
         _loc6_.wordWrap = true;
         _loc6_.autoSize = TextFieldAutoSize.CENTER;
         _loc6_.selectable = false;
         if(_loc5_)
         {
            _loc6_.htmlText = _loc4_;
         }
         else
         {
            _loc6_.text = _loc4_;
         }
         var _loc8_:int = _loc6_.height - _loc7_;
         var _loc9_:Sprite = _loc2_.getChildByName("mcborder") as Sprite;
         _loc9_.height += _loc8_;
         _loc9_.y -= _loc8_;
         _loc6_.y -= _loc8_;
         _loc2_.x = 0;
         if(_loc3_ is Player)
         {
            _loc2_.y = -75;
         }
         else
         {
            _loc10_ = _loc3_.getBounds(_loc3_);
            _loc2_.y += _loc10_.top;
         }
         _loc2_.cacheAsBitmap = true;
         _loc2_.mouseChildren = false;
         _loc2_.mouseEnabled = true;
         _loc3_.addChild(_loc2_);
         succeed(param1);
         this._content = null;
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

