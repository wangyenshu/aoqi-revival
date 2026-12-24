// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.component
{
   import com.fairygui.GComponent;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.errors.IOError;
   import flash.events.Event;
   import mmo.common.CommonUtil;
   import mmo.common.MovieType;
   import mmo.loader.SpineLoader;
   import mmo.play.compatible.H5;
   import spine.flash.SkeletonMovieClip;
   
   public class ComplexMovie extends GComponent
   {
      
      private var _type:int;
      
      private var _isPlaying:Boolean = false;
      
      public function ComplexMovie(param1:*)
      {
         var urlOrRes:* = param1;
         this._type = MovieType.NONE;
         super((function():Sprite
         {
            var _loc1_:* = undefined;
            if(urlOrRes is MovieClip)
            {
               return urlOrRes;
            }
            if(urlOrRes is String)
            {
               _loc1_ = SpineLoader.create(urlOrRes);
               if(_loc1_ == null)
               {
                  throw new IOError("Can not create SkeletonMovieClip, there is no data of " + urlOrRes);
               }
               return _loc1_;
            }
            return null;
         })());
         if(this.displayObject is SkeletonMovieClip)
         {
            this._type = MovieType.SPINE;
         }
         else if(this.displayObject is MovieClip)
         {
            this._type = MovieType.FLASH;
         }
      }
      
      public static function fixSpineUrl(param1:String) : String
      {
         return param1.replace(".spine",H5.s(".json",""));
      }
      
      public function setUseTwoColor(param1:Boolean) : void
      {
         if(Boolean(this.displayObject) && this.displayObject is SkeletonMovieClip)
         {
            SkeletonMovieClip(this.displayObject).setUseTwoColor(param1);
         }
      }
      
      public function get type() : int
      {
         return this._type;
      }
      
      public function play(param1:String = null, param2:Boolean = true) : void
      {
         var mc:MovieClip = null;
         var onEnterFrame:* = undefined;
         var name:String = param1;
         var loop:Boolean = param2;
         if(this.displayObject is SkeletonMovieClip)
         {
            SkeletonMovieClip(this.displayObject).setAnimation(name);
         }
         else if(this.displayObject is MovieClip)
         {
            MovieClip(this.displayObject).play();
         }
         if(!loop)
         {
            mc = this.displayObject as MovieClip;
            if(mc != null)
            {
               onEnterFrame = function(param1:Event):void
               {
                  if(mc.currentFrame == mc.totalFrames)
                  {
                     mc.removeEventListener(Event.ENTER_FRAME,onEnterFrame);
                     stop();
                  }
               };
               mc.addEventListener(Event.ENTER_FRAME,onEnterFrame,false,0,true);
            }
         }
         this._isPlaying = true;
      }
      
      public function stop() : void
      {
         if(this.displayObject is MovieClip)
         {
            MovieClip(this.displayObject).stop();
         }
         this._isPlaying = false;
      }
      
      public function get isPlaying() : Boolean
      {
         return this._isPlaying;
      }
      
      public function get movieNum() : int
      {
         if(this.displayObject is SkeletonMovieClip)
         {
            return SkeletonMovieClip(this.displayObject).animationNum;
         }
         if(this.displayObject is MovieClip)
         {
            return 1;
         }
         return 0;
      }
      
      public function get labels() : Array
      {
         if(this.displayObject is MovieClip)
         {
            return MovieClip(this.displayObject).currentLabels;
         }
         return null;
      }
      
      public function onceLabel(param1:String, param2:Function, param3:* = null, param4:* = null) : void
      {
         var mc:MovieClip = null;
         var frame:int = 0;
         var label:String = param1;
         var callback:Function = param2;
         var caller:* = param3;
         var args:* = param4;
         mc = this.displayObject as MovieClip;
         if(mc != null)
         {
            frame = int(CommonUtil.getFrameByName(mc,label));
            mc.addFrameScript(frame - 1,function():void
            {
               mc.addFrameScript(frame - 1,null);
               callback.apply(caller,args);
            });
         }
      }
      
      public function onceEnd(param1:Function, param2:* = null, param3:* = null) : void
      {
         var mc:MovieClip = null;
         var callback:Function = param1;
         var caller:* = param2;
         var args:* = param3;
         mc = this.displayObject as MovieClip;
         if(mc != null)
         {
            mc.addFrameScript(mc.totalFrames - 1,function():void
            {
               mc.addFrameScript(mc.totalFrames - 1,null);
               callback.apply(caller,args);
            });
         }
      }
      
      override public function dispose() : void
      {
         if(this.displayObject is SkeletonMovieClip)
         {
            SkeletonMovieClip(this.displayObject).dispose();
         }
         super.dispose();
      }
   }
}

