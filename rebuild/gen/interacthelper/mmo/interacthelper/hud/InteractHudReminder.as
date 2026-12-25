// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.hud
{
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.events.TimerEvent;
   import flash.utils.Timer;
   import mmo.common.DateUtil;
   import mmo.common.DisplayUtil;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.interacthelper.IInteractHelper;
   import mmo.interfaces.interacthelper.InteractTime;
   import mmo.loader.scheduler.ResScheduler;
   
   public class InteractHudReminder
   {
      
      private var _loading:Boolean = false;
      
      private var _icon:MovieClip;
      
      private var _fontMc:MovieClip;
      
      private var _timer:Timer = new Timer(1000,0);
      
      private var _timeRangesToday:Array = [];
      
      private var _tipsCls:String;
      
      private var _tipsUrl:String;
      
      private var _tipsName:String;
      
      public function InteractHudReminder()
      {
         super();
      }
      
      public function regHud(param1:MovieClip, param2:Object, param3:String, param4:String) : void
      {
         var icon:MovieClip = param1;
         var timeRanges:Object = param2;
         var tipsCls:String = param3;
         var tipsUrl:String = param4;
         this._icon = icon;
         this._tipsCls = tipsCls;
         this._tipsUrl = tipsUrl;
         this.setTimeRangesToday(timeRanges);
         this.startTimer();
         this._icon.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemoveIcon);
         this._icon.addEventListener(Event.ADDED_TO_STAGE,function(param1:Event):*
         {
            startTimer();
         });
      }
      
      private function startTimer() : void
      {
         this._timer.addEventListener(TimerEvent.TIMER,this.checkState);
         this._timer.start();
         this.checkState(null);
      }
      
      private function setTimeRangesToday(param1:Object) : void
      {
         var _loc2_:* = undefined;
         var _loc3_:* = undefined;
         var _loc4_:InteractTime = null;
         for(_loc2_ in param1)
         {
            _loc3_ = param1[_loc2_];
            if(_loc3_ is InteractTime)
            {
               this.pushToArray(_loc3_,_loc2_);
            }
            else if(_loc3_ is Array)
            {
               for each(_loc4_ in _loc3_)
               {
                  this.pushToArray(_loc4_,_loc2_);
               }
            }
         }
         this._timeRangesToday.sortOn("endTime");
      }
      
      private function pushToArray(param1:InteractTime, param2:int) : void
      {
         var _loc3_:int = int(DateUtil.getServerTime().day);
         if(param1.dayIndexs.indexOf(_loc3_) >= 0)
         {
            this._timeRangesToday.push({
               "startTime":this.getDateTodayWithhhmmss(param1.startTime_hhmmss),
               "endTime":this.getDateTodayWithhhmmss(param1.endTime_hhmmss),
               "frame":param2,
               "callback":param1.callback
            });
         }
      }
      
      private function getDateTodayWithhhmmss(param1:String) : Date
      {
         var _loc2_:IInteractHelper = ServiceContainer.getService(IInteractHelper);
         return _loc2_.getDateTodayWithhhmmss(param1);
      }
      
      private function onRemoveIcon(param1:Event) : void
      {
         this._timer.stop();
         DisplayUtil.stopAndRemove(this._fontMc);
         if(this._fontMc != null)
         {
            this._fontMc = null;
         }
      }
      
      private function checkState(param1:TimerEvent) : void
      {
         var _loc5_:Object = null;
         var _loc2_:Date = DateUtil.getServerTime();
         var _loc3_:int = int(this._timeRangesToday.length);
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_)
         {
            _loc5_ = this._timeRangesToday[_loc4_];
            if(_loc2_ > _loc5_["startTime"] && _loc2_ < _loc5_["endTime"])
            {
               this.showFontMc(int(_loc5_["frame"]));
               return;
            }
            _loc4_++;
         }
         if(this._fontMc)
         {
            DisplayUtil.stopAndRemove(this._fontMc);
            this._fontMc.removeEventListener(MouseEvent.CLICK,this.onClickFrontMC);
            this._fontMc = null;
         }
      }
      
      private function showFontMc(param1:int) : void
      {
         var num:int = param1;
         if(this._icon.parent == null)
         {
            DisplayUtil.stopAndRemove(this._fontMc);
            return;
         }
         if(this._fontMc == null)
         {
            ResScheduler.getResource(this._tipsUrl,function(param1:MovieClip):*
            {
               _fontMc = param1;
               _icon.parent.addChild(_fontMc);
               _fontMc.x = _icon.x - 36.05;
               _fontMc.y = 65.95;
               _fontMc.scaleX = 1;
               _fontMc.scaleY = 1;
               _fontMc.mouseEnabled = true;
               _fontMc.addEventListener(MouseEvent.CLICK,onClickFrontMC);
               _fontMc.mouseChildren = false;
               _fontMc.gotoAndStop(num);
               _fontMc.buttonMode = true;
            },this._tipsCls);
         }
         else if(this._fontMc.currentFrame != num)
         {
            this._fontMc.gotoAndStop(num);
         }
      }
      
      private function onClickFrontMC(param1:MouseEvent) : void
      {
         var _loc6_:Object = null;
         var _loc2_:Function = null;
         var _loc3_:Date = DateUtil.getServerTime();
         var _loc4_:int = int(this._timeRangesToday.length);
         var _loc5_:int = 0;
         while(_loc5_ < _loc4_)
         {
            _loc6_ = this._timeRangesToday[_loc5_];
            if(_loc3_ > _loc6_["startTime"] && _loc3_ < _loc6_["endTime"])
            {
               _loc2_ = _loc6_.callback;
               break;
            }
            _loc5_++;
         }
         if(_loc2_ == null)
         {
            return;
         }
         param1.stopImmediatePropagation();
         _loc2_.apply();
      }
   }
}

