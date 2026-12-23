// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.depth
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import mmo.common.event.EnterFrameManager;
   import mmo.play.scene.SceneManager;
   
   public class DepthManager
   {
      
      private static const FRAME_INTERVAL:int = 12;
      
      private var _isAlternatFrame:int;
      
      private var _container:DisplayObjectContainer;
      
      public function DepthManager(param1:DisplayObjectContainer)
      {
         super();
         this._isAlternatFrame = 0;
         this._container = param1;
         this.resume();
      }
      
      public function dispose() : *
      {
         EnterFrameManager.instance.removeFun(this.depthManage);
         this._container = null;
      }
      
      private function depthManage() : *
      {
         if(this._isAlternatFrame-- > 0)
         {
            return;
         }
         this.sortNow();
      }
      
      public function addChild(param1:DisplayObject) : *
      {
         this._container.addChild(param1);
         if(!SceneManager.getInstance().isSuspend)
         {
            this.sortNow();
         }
      }
      
      public function sortNow() : void
      {
         this.sortChildrenByFauxZ();
         this._isAlternatFrame = FRAME_INTERVAL;
      }
      
      public function suspend() : void
      {
         EnterFrameManager.instance.removeFun(this.depthManage);
      }
      
      public function resume() : void
      {
         this.sortNow();
         EnterFrameManager.instance.registerFun(this.depthManage,null,1);
      }
      
      private function sortChildrenByFauxZ() : void
      {
         var _loc4_:int = 0;
         var _loc5_:DisplayObject = null;
         var _loc6_:DisplayObject = null;
         var _loc1_:int = this._container.numChildren;
         if(_loc1_ < 2)
         {
            return;
         }
         var _loc2_:int = 0;
         var _loc3_:Vector.<DisplayObject> = new Vector.<DisplayObject>(_loc1_,true);
         _loc4_ = 0;
         while(_loc4_ < _loc1_)
         {
            _loc6_ = this._container.getChildAt(_loc4_);
            if(_loc6_ != null)
            {
               _loc3_[_loc2_++] = _loc6_;
            }
            _loc4_++;
         }
         if(!this.sortByDepth(_loc3_,_loc2_))
         {
            return;
         }
         _loc4_ = 0;
         while(_loc4_ < _loc2_)
         {
            _loc5_ = _loc3_[_loc4_];
            if(this._container.getChildIndex(_loc5_) != _loc4_)
            {
               this._container.setChildIndex(_loc5_,_loc4_);
            }
            _loc4_++;
         }
      }
      
      private function sortByDepth(param1:Vector.<DisplayObject>, param2:int) : Boolean
      {
         var _loc5_:Boolean = false;
         var _loc6_:int = 0;
         var _loc7_:DisplayObject = null;
         var _loc8_:DisplayObject = null;
         var _loc9_:DisplayObject = null;
         var _loc3_:Boolean = false;
         var _loc4_:int = 0;
         while(_loc4_ < param2 - 1)
         {
            _loc5_ = false;
            _loc6_ = 0;
            while(_loc6_ < param2 - 1 - _loc4_)
            {
               _loc7_ = param1[_loc6_];
               _loc8_ = param1[_loc6_ + 1];
               if(_loc7_.y > _loc8_.y)
               {
                  _loc9_ = _loc7_;
                  param1[_loc6_] = _loc8_;
                  param1[_loc6_ + 1] = _loc9_;
                  _loc5_ = true;
                  _loc3_ = true;
               }
               _loc6_++;
            }
            if(!_loc5_)
            {
               break;
            }
            _loc4_++;
         }
         return _loc3_;
      }
   }
}

