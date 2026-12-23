// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt.redisrank.render
{
   import com.fairygui.Controller;
   import com.fairygui.GObject;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import mmo.common.event.EnterFrameManager;
   import mmo.common.vsp.FC;
   import mmo.play.dialog.InteractUtil;
   
   public class SlideShowRenderer extends NormalCellRenderer
   {
      
      private var _count:int;
      
      private var _enterFrameManager:EnterFrameManager;
      
      private var _isPausing:Boolean = false;
      
      private var _totalFrames:int;
      
      private var _curFrame:int = 1;
      
      private var _nextTriggerCount:int = 0;
      
      public function SlideShowRenderer(param1:*)
      {
         super(param1);
      }
      
      private function get isMouseOverStop() : Boolean
      {
         if(!checkIsDataEmpty())
         {
            return _data["isMouseOverStop"];
         }
         return false;
      }
      
      private function get interval() : int
      {
         if(!checkIsDataEmpty())
         {
            return _data["interval"];
         }
         return 24;
      }
      
      private function get nextTriggerFun() : Function
      {
         if(!checkIsDataEmpty())
         {
            return _data["nextTriggerFun"];
         }
         return null;
      }
      
      override protected function initClickMap(param1:Object) : void
      {
         super.initClickMap(param1);
      }
      
      override protected function initListener() : void
      {
         super.initListener();
         var _loc1_:* = _setResPacker.getChild("");
         if(Boolean(_loc1_))
         {
            _loc1_.addEventListener(MouseEvent.MOUSE_OVER,this.onMouseOverFun);
            _loc1_.addEventListener(MouseEvent.MOUSE_OUT,this.onMouseOutFun);
            this._enterFrameManager = EnterFrameManager.create();
            this._enterFrameManager.registerFun(this.onEnterFrame,null,1);
         }
      }
      
      private function onEnterFrame() : void
      {
         if(!this._isPausing)
         {
            ++this._count;
            if(this._count >= this.interval)
            {
               this.nextFrame();
               ++this._nextTriggerCount;
               InteractUtil.applyCallback(this.nextTriggerFun,[this._nextTriggerCount]);
            }
         }
      }
      
      private function nextFrame() : void
      {
         this._count = 0;
         ++this._curFrame;
         if(this._curFrame > this._totalFrames)
         {
            this._curFrame = 1;
         }
         _setResPacker.setFrame("",this._curFrame);
      }
      
      private function onMouseOverFun(param1:MouseEvent) : void
      {
         if(this.isMouseOverStop)
         {
            this._isPausing = true;
         }
      }
      
      private function onMouseOutFun(param1:MouseEvent) : void
      {
         if(this.isMouseOverStop)
         {
            this._isPausing = false;
         }
      }
      
      override protected function setWhenDataNotEmpty() : void
      {
         var _loc2_:Controller = null;
         super.setWhenDataNotEmpty();
         var _loc1_:* = _setResPacker.getChild("");
         if(_loc1_ is GObject)
         {
            _loc2_ = FC(_loc1_);
            this._totalFrames = Boolean(_loc2_) ? int(_loc2_.pageCount) : 1;
         }
         else
         {
            this._totalFrames = MovieClip(_loc1_).totalFrames;
         }
         this._curFrame = 1;
         _setResPacker.setFrame("",this._curFrame);
         InteractUtil.applyCallback(this.nextTriggerFun,[this._nextTriggerCount]);
      }
      
      override public function dispose() : void
      {
         super.dispose();
         var _loc1_:* = _setResPacker.getChild("");
         if(Boolean(_loc1_))
         {
            _loc1_.removeEventListener(MouseEvent.MOUSE_OVER,this.onMouseOverFun);
            _loc1_.removeEventListener(MouseEvent.MOUSE_OUT,this.onMouseOutFun);
         }
         this._enterFrameManager.removeFun(this.onEnterFrame);
      }
   }
}

