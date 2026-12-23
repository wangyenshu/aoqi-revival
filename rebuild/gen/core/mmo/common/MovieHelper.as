// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import com.greensock.TweenLite;
   import com.greensock.easing.Linear;
   import flash.display.FrameLabel;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   
   public class MovieHelper
   {
      
      public function MovieHelper()
      {
         super();
      }
      
      public static function stopPlayWithTweenLite(param1:MovieClip) : void
      {
         TweenLite.killTweensOf(param1);
      }
      
      public static function playMovieClipOnlyPlay(param1:MovieClip, param2:Function = null, param3:Array = null, param4:int = 25) : void
      {
         var hasCallBack:Boolean = false;
         var playFinish:Function = null;
         var onClickMovie:Function = null;
         var movie:MovieClip = param1;
         var callBack:Function = param2;
         var argArr:Array = param3;
         var frameRate:int = param4;
         playFinish = function():void
         {
            callFinish();
         };
         var callFinish:Function = function():void
         {
            if(Boolean(movie))
            {
               movie.gotoAndStop(movie.totalFrames);
               movie.removeEventListener(MouseEvent.CLICK,onClickMovie);
               movie = null;
            }
            if(hasCallBack)
            {
               return;
            }
            hasCallBack = true;
            if(callBack != null)
            {
               callBack.apply(null,argArr);
            }
         };
         onClickMovie = function(param1:MouseEvent):void
         {
            if(param1.target.name == "btnClose")
            {
               TweenLite.killTweensOf(movie);
               callFinish();
            }
         };
         hasCallBack = false;
         movie.gotoAndPlay(2);
         movie.removeEventListener(MouseEvent.CLICK,onClickMovie);
         movie.addEventListener(MouseEvent.CLICK,onClickMovie);
         TweenLite.to(movie,movie.totalFrames / frameRate,{
            "frame":movie.totalFrames,
            "onComplete":playFinish,
            "ease":Linear.easeNone
         });
      }
      
      public static function playWordMovie(param1:MovieClip, param2:*, param3:Function = null) : void
      {
         var _loc5_:* = undefined;
         if(param1 == null)
         {
            param3 == null || param3.apply();
            return;
         }
         param1.gotoAndPlay(2);
         var _loc4_:MovieClip = param1["mc"];
         if(Boolean(_loc4_))
         {
            _loc5_ = _loc4_["mcNum"];
            if(!_loc5_)
            {
               _loc5_ = _loc4_["txt"];
            }
            if(Boolean(_loc5_))
            {
               if(_loc5_ is MovieClip)
               {
                  NumberUtil.setNumMc(_loc5_,int(param2));
               }
               else if(_loc5_ is TextField)
               {
                  TextField(_loc5_).text = param2 + "";
               }
            }
         }
         playMovieClipOnlyPlay(param1,param3);
      }
      
      public static function playLotteryMovieByLabel(param1:MovieClip, param2:String, param3:Function = null, param4:Boolean = true, param5:Number = 0.1) : int
      {
         var frame:int = 0;
         var mcMovie:MovieClip = param1;
         var targetLabel:String = param2;
         var callBack:Function = param3;
         var needAutoHide:Boolean = param4;
         var delayCallSecond:Number = param5;
         if(mcMovie == null)
         {
            CommonUtil.applyCallback(callBack);
            return -1;
         }
         mcMovie.visible = true;
         frame = getFrameByLabel(mcMovie,targetLabel);
         if(frame < 0)
         {
            frame = mcMovie.totalFrames;
         }
         frame -= 1;
         mcMovie.addFrameScript(frame,function():*
         {
            mcMovie.stop();
            mcMovie.addFrameScript(frame,null);
            TweenLite.delayedCall(delayCallSecond,function():*
            {
               if(needAutoHide)
               {
                  mcMovie.visible = false;
               }
               CommonUtil.applyCallback(callBack);
            });
         });
         mcMovie.gotoAndPlay(2);
         return frame;
      }
      
      public static function getFrameByLabel(param1:MovieClip, param2:String) : int
      {
         var _loc5_:FrameLabel = null;
         var _loc3_:Array = param1.currentLabels;
         var _loc4_:int = 0;
         while(_loc4_ < _loc3_.length)
         {
            _loc5_ = _loc3_[_loc4_];
            if(_loc5_.name == param2)
            {
               return _loc5_.frame;
            }
            _loc4_++;
         }
         return -1;
      }
      
      public static function playMovieCallBackWithLabel(param1:MovieClip, param2:String, param3:Function = null, param4:Boolean = false) : int
      {
         var frame:int = 0;
         var mcMovie:MovieClip = param1;
         var targetLabel:String = param2;
         var callBack:Function = param3;
         var needStop:Boolean = param4;
         if(mcMovie == null)
         {
            CommonUtil.applyCallback(callBack);
            return -1;
         }
         mcMovie.visible = true;
         frame = getFrameByLabel(mcMovie,targetLabel);
         if(frame < 0)
         {
            frame = mcMovie.totalFrames;
         }
         frame -= 1;
         mcMovie.addFrameScript(frame,function():*
         {
            if(needStop)
            {
               mcMovie.stop();
            }
            mcMovie.addFrameScript(frame,null);
            CommonUtil.applyCallback(callBack);
         });
         mcMovie.gotoAndPlay(2);
         return frame;
      }
      
      public static function playMovieWithLabel(param1:MovieClip, param2:Object = null, param3:Function = null) : int
      {
         var currentLabels:Array;
         var jumpFrameLabels:Vector.<FrameLabel>;
         var preFlagFrame:int;
         var targetFrameLabel:FrameLabel = null;
         var callFrameLabel:FrameLabel = null;
         var i:int = 0;
         var targetFrame:int = 0;
         var curFrame:int = 0;
         var frameLabel:FrameLabel = null;
         var mcMovie:MovieClip = param1;
         var params:Object = param2;
         var callback:Function = param3;
         var addJumpScript:Function = function(param1:FrameLabel):int
         {
            var jumpTargetFrame:int = 0;
            var jumpFrameLabel:FrameLabel = param1;
            if(jumpFrameLabel.name.indexOf("jump_") == 0)
            {
               jumpTargetFrame = getFrameByLabel(mcMovie,jumpFrameLabel.name.split("jump_")[1]);
            }
            else
            {
               jumpTargetFrame = targetFrame;
            }
            mcMovie.addFrameScript(jumpFrameLabel.frame - 1,function():void
            {
               mcMovie.gotoAndPlay(jumpTargetFrame);
               mcMovie.addFrameScript(jumpFrameLabel.frame - 1,null);
            });
            return jumpTargetFrame;
         };
         if(mcMovie == null)
         {
            CommonUtil.applyCallback(callback);
            return -1;
         }
         params = params == null ? {} : params;
         if(!params.hasOwnProperty("start"))
         {
            params["start"] = 2;
         }
         if(!params.hasOwnProperty("stop"))
         {
            params["stop"] = true;
         }
         if(!params.hasOwnProperty("delay"))
         {
            params["delay"] = 0;
         }
         if(!params.hasOwnProperty("hide"))
         {
            params["hide"] = true;
         }
         currentLabels = mcMovie.currentLabels;
         jumpFrameLabels = new Vector.<FrameLabel>();
         i = 0;
         while(i < currentLabels.length)
         {
            frameLabel = currentLabels[i];
            if(frameLabel.name.indexOf("jump") == 0)
            {
               jumpFrameLabels.push(frameLabel);
            }
            if(Boolean(params["target"]) && frameLabel.name == params["target"])
            {
               targetFrameLabel = frameLabel;
            }
            if(frameLabel.name == "call")
            {
               callFrameLabel = frameLabel;
            }
            i++;
         }
         if(Boolean(callFrameLabel))
         {
            targetFrame = callFrameLabel.frame;
         }
         else if(Boolean(targetFrameLabel))
         {
            targetFrame = targetFrameLabel.frame;
         }
         else
         {
            targetFrame = mcMovie.totalFrames;
         }
         mcMovie.addFrameScript(targetFrame - 1,function():*
         {
            params["stop"] && mcMovie.stop();
            mcMovie.addFrameScript(targetFrame - 1,null);
            TweenLite.delayedCall(params["delay"],function():void
            {
               if(Boolean(params["hide"]))
               {
                  mcMovie.visible = false;
                  mcMovie.gotoAndStop(1);
               }
               CommonUtil.applyCallback(callback);
            });
         });
         jumpFrameLabels = jumpFrameLabels.sort(function(param1:FrameLabel, param2:FrameLabel):int
         {
            return param1.frame - param2.frame;
         });
         preFlagFrame = 0;
         i = 0;
         while(i < jumpFrameLabels.length)
         {
            curFrame = jumpFrameLabels[i].frame;
            if(!(curFrame > preFlagFrame && curFrame < targetFrame))
            {
               break;
            }
            curFrame = addJumpScript(jumpFrameLabels[i]);
            i++;
         }
         mcMovie.visible = true;
         mcMovie.gotoAndPlay(params["start"]);
         return targetFrame;
      }
   }
}

