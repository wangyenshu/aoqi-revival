// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.dt
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.MovieClip;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import mmo.common.utils.panel.modaldialog.ModalDialogManager;
   
   public class SuperPlayer
   {
      
      private static function FUNC_DO_NOTHING():void
      {
      }
      private var _holding:Boolean = false;
      
      private var _mv:MovieClip;
      
      private var _callback:Function;
      
      private var _vars:Object;
      
      public function SuperPlayer()
      {
         super();
      }
      
      private static function addMovie(param1:MovieClip, param2:DisplayObjectContainer, param3:Object = null) : void
      {
         if(Boolean(optValue(param3,"always",false)))
         {
            return;
         }
         if(param2 == null)
         {
            ModalDialogManager.getInstance().addModalDialog(param1,-1,0,!optValue(param3,"notGray",false),0,0,true);
         }
         else
         {
            param2.addChild(param1);
         }
      }
      
      private static function playMovie(param1:MovieClip, param2:Function, param3:Object = null) : void
      {
         new SuperPlayer().init(param1,param2,param3).begin();
      }
      
      private static function removeMovie(param1:MovieClip, param2:DisplayObjectContainer, param3:Object = null) : void
      {
         if(param1.parent == null)
         {
            return;
         }
         if(Boolean(optValue(param3,"always",false)))
         {
            return;
         }
         if(param2 == null)
         {
            ModalDialogManager.getInstance().removeModalDialog(param1,0);
         }
         else
         {
            param2.removeChild(param1);
         }
      }
      
      public static function playContinuosMovie(param1:MovieClip, param2:Function, param3:Object = null) : void
      {
         var container:DisplayObjectContainer = null;
         var mv:MovieClip = param1;
         var callback:Function = param2;
         var vars:Object = param3;
         container = optValue(vars,"container",null);
         var callbackT:Function = function(param1:Boolean):*
         {
            if(param1)
            {
               removeMovie(mv,container);
               if(callback != null)
               {
                  callback();
               }
            }
         };
         addMovie(mv,container,vars);
         playMovie(mv,callbackT,vars);
      }
      
      public static function playSegmentMovie(param1:MovieClip, param2:Function, param3:Object = null) : void
      {
         var container:DisplayObjectContainer = null;
         var frame:int = 0;
         var playT:Function = null;
         var mv:MovieClip = param1;
         var callback:Function = param2;
         var vars:Object = param3;
         playT = function(param1:Boolean):void
         {
            if(!param1 || ++frame > mv.totalFrames)
            {
               callbackT(param1);
            }
            else
            {
               mv.gotoAndStop(frame);
               mv.getChildAt(0);
               playMovie(mv.getChildAt(0) as MovieClip,playT,vars);
            }
         };
         container = optValue(vars,"container",null);
         frame = 0;
         var callbackT:Function = function(param1:Boolean):*
         {
            if(param1)
            {
               if(callback != null)
               {
                  callback();
               }
               removeMovie(mv,container);
            }
         };
         addMovie(mv,container);
         playT(true);
      }
      
      private static function optValue(param1:Object, param2:String, param3:*) : *
      {
         var _loc4_:* = undefined;
         if(param1 == null)
         {
            return param3;
         }
         _loc4_ = param1[param2];
         return _loc4_ != null ? _loc4_ : param3;
      }
      
      protected function init(param1:MovieClip, param2:Function, param3:Object) : SuperPlayer
      {
         this._mv = param1;
         this._callback = param2;
         this._vars = param3;
         return this;
      }
      
      protected function isFrameStepMode() : Boolean
      {
         return optValue(this._vars,"frameStep",false);
      }
      
      protected function begin() : void
      {
         this._mv.addEventListener(MouseEvent.CLICK,this.onClick);
         this._mv.addEventListener(Event.ENTER_FRAME,this.onEnterFrame);
         this._mv.addEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
         if(this.isFrameStepMode())
         {
            this._mv.gotoAndStop(1);
         }
         else
         {
            this._mv.gotoAndPlay(1);
         }
      }
      
      protected function continuePlay() : void
      {
         if(!this.isFrameStepMode())
         {
            this._mv.play();
         }
         this._holding = false;
         if(this._mv.currentFrame == this._mv.totalFrames)
         {
            this.onEnterFrame(null);
         }
      }
      
      protected function end() : void
      {
         if(this._callback != null)
         {
            this._callback(this._mv.stage != null);
         }
         this._mv.stop();
         this._mv.removeEventListener(MouseEvent.CLICK,this.onClick);
         this._mv.removeEventListener(Event.ENTER_FRAME,this.onEnterFrame);
         this._mv.removeEventListener(Event.REMOVED_FROM_STAGE,this.onRemovedFromStage);
      }
      
      protected function onClick(param1:MouseEvent) : void
      {
         var _loc2_:Function = null;
         if(param1.target is DisplayObject)
         {
            if((param1.target as DisplayObject).name == "dContinue")
            {
               _loc2_ = optValue(this._vars,"continueCallback",FUNC_DO_NOTHING);
               if(_loc2_.length == 0)
               {
                  _loc2_();
                  this.continuePlay();
               }
               else
               {
                  if(_loc2_.length != 1)
                  {
                     throw new Error("Invalid param length of function continueCallback: " + _loc2_.length);
                  }
                  _loc2_(this.continuePlay);
               }
            }
            else if((param1.target as DisplayObject).name == "dClose")
            {
               this.end();
            }
         }
      }
      
      protected function onEnterFrame(param1:Event) : void
      {
         if(this._holding)
         {
            return;
         }
         if(this.isFrameStepMode())
         {
            this._mv.gotoAndStop(this._mv.currentFrame + 1);
         }
         var _loc2_:Function = optValue(this._vars,"updateFunc",null);
         if(_loc2_ != null)
         {
            if(_loc2_.length == 1)
            {
               _loc2_(this._mv);
            }
            else if(_loc2_.length == 2)
            {
               _loc2_(this._mv,this.end);
            }
            else if(_loc2_.length == 3)
            {
               _loc2_(this._mv,this.end,this.continuePlay);
            }
         }
         var _loc3_:String = this._mv.currentFrameLabel;
         if(param1 != null && _loc3_ != null && _loc3_ == "pause")
         {
            this._holding = true;
            this._mv.stop();
         }
         else if(this._mv.currentFrame == this._mv.totalFrames)
         {
            this.end();
         }
      }
      
      protected function onRemovedFromStage(param1:Event) : void
      {
         this._callback = null;
         this.end();
      }
   }
}

