// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.viewloader
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.system.ApplicationDomain;
   import mmo.common.DisplayUtil;
   import mmo.loader.scheduler.ResPriority;
   import mmo.loader.scheduler.ResScheduler;
   
   public class ViewContainer extends Sprite
   {
      
      public static const ON_SET_VIEW:String = "onSetView";
      
      public var isWaiting:Boolean;
      
      private var waitingMovie:Sprite;
      
      private var containerWidth:Number;
      
      private var containerHeight:Number;
      
      public function ViewContainer(param1:Number, param2:Number)
      {
         super();
         this.containerHeight = param2;
         this.containerWidth = param1;
      }
      
      public static function createView(param1:DisplayObject, param2:Number, param3:Number) : ViewContainer
      {
         var _loc4_:ViewContainer = new ViewContainer(param2,param3);
         _loc4_.addView(param1);
         return _loc4_;
      }
      
      public static function creatWaitingView(param1:Number, param2:Number, param3:Sprite = null) : ViewContainer
      {
         var vc:ViewContainer = null;
         var cls:Class = null;
         var movie:MovieClip = null;
         var min:Number = NaN;
         var width:Number = param1;
         var height:Number = param2;
         var waitingMovie:Sprite = param3;
         vc = new ViewContainer(width,height);
         vc.isWaiting = true;
         if(waitingMovie == null)
         {
            waitingMovie = new Sprite();
            if(ApplicationDomain.currentDomain.hasDefinition("mmo.common.viewloader.WaitingMovie"))
            {
               cls = ApplicationDomain.currentDomain.getDefinition("mmo.common.viewloader.WaitingMovie") as Class;
               movie = new cls() as MovieClip;
               min = width > height ? height : width;
               if(min > 0 && min < movie.width)
               {
                  movie.width = min;
                  movie.height = min;
               }
               waitingMovie.addChild(movie);
            }
            else
            {
               ResScheduler.getResource("library_res/common_res_progress",function(param1:MovieClip):*
               {
                  var _loc2_:Number = NaN;
                  if(vc.isWaiting && waitingMovie != null)
                  {
                     waitingMovie.addChild(param1);
                     _loc2_ = width > height ? height : width;
                     if(_loc2_ > 0 && _loc2_ < param1.width)
                     {
                        param1.width = _loc2_;
                        param1.height = _loc2_;
                     }
                  }
               },"mmo.common.viewloader.WaitingMovie",null,null,ResPriority.HIGHEST);
            }
         }
         waitingMovie.addEventListener(Event.REMOVED_FROM_STAGE,function(param1:Event):void
         {
            var _loc2_:Sprite = param1.target as Sprite;
            DisplayUtil.stop(_loc2_);
         },false,0,true);
         vc.waitingMovie = waitingMovie;
         vc.addChild(vc.waitingMovie);
         vc.middleView(vc.waitingMovie);
         return vc;
      }
      
      public function setView(param1:DisplayObject) : void
      {
         this.isWaiting = false;
         if(this.waitingMovie != null)
         {
            DisplayUtil.stop(this.waitingMovie);
            this.waitingMovie = null;
         }
         while(this.numChildren > 0)
         {
            this.removeChildAt(0);
         }
         this.addView(param1);
         this.dispatchEvent(new Event(ON_SET_VIEW));
      }
      
      public function dispose() : void
      {
         this.isWaiting = false;
         if(this.waitingMovie != null)
         {
            DisplayUtil.stopAndRemove(this.waitingMovie);
            this.waitingMovie = null;
         }
         while(this.numChildren > 0)
         {
            this.removeChildAt(0);
         }
      }
      
      private function addView(param1:DisplayObject) : void
      {
         this.addChild(param1);
         this.scaleView(param1);
         this.middleView(param1);
      }
      
      private function scaleView(param1:DisplayObject) : void
      {
         if(this.containerWidth > 0 && this.containerHeight > 0 && (param1.width > this.containerWidth || param1.height > this.containerHeight))
         {
            DisplayUtil.scaleDisplay(param1,this.containerWidth,this.containerHeight);
         }
      }
      
      private function middleView(param1:DisplayObject) : void
      {
         if(this.containerWidth > 0 && this.containerHeight > 0)
         {
            DisplayUtil.middleDisplay(param1,this.containerWidth,this.containerHeight);
         }
         else
         {
            DisplayUtil.leftUpDisplay(param1);
         }
      }
   }
}

