// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.bubble
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.TimerEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.utils.Timer;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.region.Translator;
   
   internal class Bubble extends MovieClip
   {
      
      private var target:DisplayObject;
      
      private var viewRes:Sprite;
      
      private var wordQueue:Array = [];
      
      private var appearTimer:Timer;
      
      private var disappearTimer:Timer;
      
      private var words:Array;
      
      private var appearTime:int;
      
      private var disappearTime:int;
      
      private var times:int;
      
      private var count:int = 0;
      
      private var curIndex:int;
      
      private var isDisposed:Boolean = false;
      
      public function Bubble(param1:DisplayObject, param2:Array, param3:int, param4:int, param5:int, param6:int)
      {
         var _loc7_:String = null;
         super();
         this.target = param1;
         this.words = param2;
         this.appearTime = param3;
         this.disappearTime = param4;
         this.times = param5;
         switch(param6)
         {
            case BubbleTypes.LEFT_BOTTOM:
               _loc7_ = "mmo.common.BubbleLeftBottom";
               break;
            case BubbleTypes.LEFT_TOP:
               _loc7_ = "mmo.common.BubbleLeftTop";
               break;
            case BubbleTypes.RIGHT_BOTTOM:
               _loc7_ = "mmo.common.BubbleRightBottom";
               break;
            case BubbleTypes.RIGHT_TOP:
               _loc7_ = "mmo.common.BubbleRightTop";
               break;
            case BubbleTypes.LEFT_MIN:
               _loc7_ = "mmo.common.BubbleLeftMin";
               break;
            case BubbleTypes.RIGHT_MIN:
               _loc7_ = "mmo.common.BubbleRightMin";
         }
         ResScheduler.getResource("library_res/common_res_bubble",this.onGetView,_loc7_);
      }
      
      private function onGetView(param1:Sprite) : void
      {
         if(this.isDisposed)
         {
            return;
         }
         if(this.target == null)
         {
            return;
         }
         this.viewRes = param1;
         this.addChild(this.viewRes);
         this.parseWord();
         this.showBubble();
         this.setTimer();
      }
      
      public function get displayTarget() : DisplayObject
      {
         return this.target;
      }
      
      public function dispose() : void
      {
         this.isDisposed = true;
         if(this.appearTimer != null)
         {
            this.appearTimer.stop();
            this.appearTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onAppearEnd);
            this.appearTimer = null;
         }
         if(this.disappearTimer != null)
         {
            this.disappearTimer.stop();
            this.disappearTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onDisappearEnd);
            this.disappearTimer = null;
         }
         this.target = null;
         this.viewRes = null;
         this.wordQueue = null;
      }
      
      private function parseWord() : void
      {
         var _loc1_:String = null;
         for each(_loc1_ in this.words)
         {
            this.wordQueue.push(_loc1_);
         }
      }
      
      private function setTimer() : *
      {
         if(this.appearTimer != null)
         {
            this.appearTimer.stop();
            this.appearTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onAppearEnd);
         }
         if(this.disappearTimer != null)
         {
            this.disappearTimer.stop();
            this.disappearTimer.removeEventListener(TimerEvent.TIMER_COMPLETE,this.onDisappearEnd);
         }
         this.appearTimer = new Timer(1000,this.appearTime);
         this.disappearTimer = new Timer(1000,this.disappearTime);
         this.appearTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onAppearEnd);
         this.disappearTimer.addEventListener(TimerEvent.TIMER_COMPLETE,this.onDisappearEnd);
         this.appearTimer.start();
      }
      
      private function showBubble() : void
      {
         if(this.curIndex >= this.wordQueue.length)
         {
            this.curIndex = 0;
         }
         var _loc1_:TextField = this.viewRes.getChildByName("txt") as TextField;
         _loc1_.visible = true;
         var _loc2_:int = _loc1_.height;
         _loc1_.wordWrap = true;
         _loc1_.autoSize = TextFieldAutoSize.CENTER;
         _loc1_.selectable = false;
         _loc1_.htmlText = Translator.translate(this.wordQueue[this.curIndex]);
         var _loc3_:int = _loc1_.height - _loc2_;
         var _loc4_:MovieClip = this.viewRes.getChildByName("back") as MovieClip;
         _loc4_.height += _loc3_;
         _loc4_.y -= _loc3_;
         _loc1_.y -= _loc3_;
         _loc4_.visible = true;
      }
      
      private function onAppearEnd(param1:TimerEvent) : void
      {
         ++this.curIndex;
         this.appearTimer.stop();
         var _loc2_:TextField = this.viewRes.getChildByName("txt") as TextField;
         if(_loc2_ == null)
         {
            return;
         }
         _loc2_.visible = false;
         var _loc3_:MovieClip = this.viewRes.getChildByName("back") as MovieClip;
         _loc3_.visible = false;
         if(this.curIndex < this.wordQueue.length || this.times == 0)
         {
            this.disappearTimer.reset();
            this.disappearTimer.start();
         }
         else if(this.times > 0)
         {
            ++this.count;
            if(this.count >= this.times)
            {
               this.dispatchEvent(new BubbleEvent(BubbleEvent.ON_BUBBLE_END,{"target":this.target}));
            }
            else
            {
               this.disappearTimer.reset();
               this.disappearTimer.start();
            }
         }
      }
      
      private function onDisappearEnd(param1:TimerEvent) : void
      {
         this.disappearTimer.stop();
         this.appearTimer.reset();
         this.appearTimer.start();
         this.showBubble();
      }
   }
}

