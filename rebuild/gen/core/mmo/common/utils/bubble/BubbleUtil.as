// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.bubble
{
   import flash.display.DisplayObject;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.MouseEvent;
   import flash.utils.Dictionary;
   import mmo.common.DisplayUtil;
   
   public class BubbleUtil extends EventDispatcher
   {
      
      private static var _instance:BubbleUtil;
      
      private var bubbleMap:Dictionary = new Dictionary();
      
      private var clickFuncMap:Dictionary = new Dictionary();
      
      private var bubbleEndFuncMap:Dictionary = new Dictionary();
      
      public function BubbleUtil()
      {
         super();
      }
      
      public static function get instance() : BubbleUtil
      {
         if(_instance == null)
         {
            _instance = new BubbleUtil();
         }
         return _instance;
      }
      
      public function addBubble(param1:DisplayObject, param2:Array, param3:int, param4:int, param5:int = 2, param6:int = 3, param7:int = 0, param8:int = 0, param9:Function = null, param10:Number = 1) : void
      {
         this.addBubbleToTargetParent(param1,param2,param3,param4,param5,param6,param7,param8,false,null,param9,param10);
      }
      
      private function addBubbleToTargetParent(param1:DisplayObject, param2:Array, param3:int, param4:int, param5:int, param6:int, param7:int, param8:int, param9:Boolean = false, param10:Function = null, param11:Function = null, param12:Number = 1) : void
      {
         var _loc13_:Bubble = null;
         if(param1 == null || param1.parent == null || param2 == null || param2.length <= 0)
         {
            return;
         }
         _loc13_ = this.bubbleMap[param1];
         if(_loc13_ != null)
         {
            this.removeBubble(param1);
         }
         this.clickFuncMap[param1] = param10;
         this.bubbleEndFuncMap[param1] = param11;
         _loc13_ = new Bubble(param1,param2,param5,param6,param7,param8);
         param1.parent.addChild(_loc13_);
         _loc13_.scaleX = _loc13_.scaleY = param12;
         _loc13_.x = param3;
         _loc13_.y = param4;
         TxtPoistionOffsetHelper.fixPosition(param8,_loc13_,param12);
         this.bubbleMap[param1] = _loc13_;
         param1.addEventListener(Event.REMOVED_FROM_STAGE,this.onTargetRemoved);
         _loc13_.addEventListener(BubbleEvent.ON_BUBBLE_END,this.onBubbleEnd);
         if(param9)
         {
            _loc13_.buttonMode = true;
            _loc13_.mouseChildren = false;
            _loc13_.addEventListener(MouseEvent.CLICK,this.onClickBubble);
         }
      }
      
      public function addClickBubble(param1:DisplayObject, param2:Array, param3:int, param4:int, param5:int = 2, param6:int = 3, param7:int = 0, param8:int = 0, param9:Function = null, param10:Function = null) : void
      {
         this.addBubbleToTargetParent(param1,param2,param3,param4,param5,param6,param7,param8,true,param9,param10);
      }
      
      private function onTargetRemoved(param1:Event) : void
      {
         this.removeBubble(param1.target as DisplayObject);
      }
      
      public function removeBubble(param1:DisplayObject) : void
      {
         if(param1 == null)
         {
            return;
         }
         var _loc2_:Bubble = this.bubbleMap[param1];
         if(_loc2_ == null)
         {
            return;
         }
         param1.removeEventListener(Event.REMOVED_FROM_STAGE,this.onTargetRemoved);
         _loc2_.removeEventListener(BubbleEvent.ON_BUBBLE_END,this.onBubbleEnd);
         _loc2_.removeEventListener(MouseEvent.CLICK,this.onClickBubble);
         _loc2_.dispose();
         DisplayUtil.stopAndRemove(_loc2_);
         this.removeBubbleMap(param1);
         this.removeClickFuncMap(param1);
         this.removeBubbleEndFuncMapMap(param1);
      }
      
      private function removeBubbleMap(param1:DisplayObject) : void
      {
         this.bubbleMap[param1] = null;
         delete this.bubbleMap[param1];
      }
      
      private function removeClickFuncMap(param1:DisplayObject) : void
      {
         this.clickFuncMap[param1] = null;
         delete this.clickFuncMap[param1];
      }
      
      private function removeBubbleEndFuncMapMap(param1:DisplayObject) : void
      {
         this.bubbleEndFuncMap[param1] = null;
         delete this.bubbleEndFuncMap[param1];
      }
      
      private function onBubbleEnd(param1:BubbleEvent) : void
      {
         var _loc2_:DisplayObject = Bubble(param1.target).displayTarget;
         var _loc3_:Function = this.bubbleEndFuncMap[_loc2_];
         this.removeBubble(_loc2_);
         if(_loc3_ != null)
         {
            _loc3_.apply();
         }
         this.dispatchEvent(param1.clone());
      }
      
      private function onClickBubble(param1:MouseEvent) : void
      {
         var _loc2_:DisplayObject = Bubble(param1.currentTarget).displayTarget;
         var _loc3_:Function = this.clickFuncMap[_loc2_];
         if(_loc3_ != null)
         {
            _loc3_.apply();
         }
         this.removeBubble(_loc2_);
      }
   }
}

