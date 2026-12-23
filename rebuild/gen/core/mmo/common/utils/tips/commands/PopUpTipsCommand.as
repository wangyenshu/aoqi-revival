// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.commands
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.InteractiveObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Point;
   import mmo.common.DisplayUtil;
   import mmo.common.utils.tips.TipsInfo;
   import mmo.common.utils.tips.TipsManager;
   import mmo.loader.LoaderContainer;
   import mmo.loader.layer.LayerManager;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class PopUpTipsCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      private var _info:TipsInfo;
      
      private var _target:InteractiveObject;
      
      private var _tips:Sprite;
      
      private var _orgX:Number;
      
      private var _orgY:Number;
      
      private var _isCancel:Boolean;
      
      public function PopUpTipsCommand()
      {
         super();
         this._isCancel = false;
      }
      
      override public function execute(param1:Object) : void
      {
         var _loc2_:DisplayObjectContainer = null;
         this._content = param1;
         this._info = param1["info"] as TipsInfo;
         this._tips = param1["tips"] as Sprite;
         this._target = param1["target"] as InteractiveObject;
         if(LayerManager.getCurrentLayer() == LayerManager.BASE_LAYER)
         {
            _loc2_ = LayerManager.getBaseTips();
         }
         else
         {
            _loc2_ = LayerManager.getFightingTips();
         }
         this._orgX = LoaderContainer.instance.stage.mouseX;
         this._orgY = LoaderContainer.instance.stage.mouseY;
         var _loc3_:Point = TipsManager.getInstance().getTipsTargetPosition(this._tips,this._info);
         this._info.popUp(_loc2_,this._tips,this._orgX,this._orgY,_loc3_.x,_loc3_.y,this.onPopUp);
      }
      
      override public function cancel() : void
      {
         this._isCancel = true;
         this._info.stopPop();
         this._content = null;
         this._tips = null;
         this._target = null;
         super.cancel();
      }
      
      private function onPopUp(param1:DisplayObject) : void
      {
         if(this._isCancel)
         {
            DisplayUtil.stopAndRemove(param1);
            this._content = null;
            return;
         }
         this.succeed(this._content);
         this._info.stopPop();
         this._tips = null;
         this._target = null;
         this._content = null;
      }
      
      private function mouseMoveHandler(param1:MouseEvent) : void
      {
         var _loc4_:Point = null;
         var _loc2_:Number = Number(LoaderContainer.instance.stage.mouseX);
         var _loc3_:Number = Number(LoaderContainer.instance.stage.mouseY);
         if(Math.abs(_loc2_ - this._orgX) + Math.abs(_loc3_ - this._orgY) > 6)
         {
            _loc4_ = TipsManager.getInstance().getTipsTargetPosition(this._tips,this._info);
            this._info.adjustTargetPosition(_loc4_.x,_loc4_.y);
         }
      }
   }
}

