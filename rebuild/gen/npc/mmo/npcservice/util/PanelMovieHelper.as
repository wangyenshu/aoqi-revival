// LATER: decompiled from the live npc/npcservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.npcservice.util
{
   import com.greensock.TweenLite;
   import com.greensock.data.TweenLiteVars;
   import com.greensock.easing.Quad;
   import flash.display.BlendMode;
   import flash.display.Sprite;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   
   public class PanelMovieHelper
   {
      
      public function PanelMovieHelper()
      {
         super();
      }
      
      public static function setChoiceInMovie(param1:Sprite, param2:Function = null) : void
      {
         var delayFrame:int;
         var delayVar:TweenLiteVars;
         var offsetY:Number = NaN;
         var container:Sprite = param1;
         var onEndMovie:Function = param2;
         if(container == null)
         {
            return;
         }
         TweenLite.killTweensOf(container);
         offsetY = 25;
         container.y += offsetY;
         container.alpha = 0;
         container.cacheAsBitmap = true;
         delayFrame = 10;
         delayVar = new TweenLiteVars();
         delayVar.useFrames(true);
         delayVar.onComplete(function():*
         {
            var tweenVar:TweenLiteVars = new TweenLiteVars();
            tweenVar.useFrames(true);
            tweenVar.prop("alpha",1);
            tweenVar.prop("y",container.y - offsetY);
            tweenVar.onComplete(function onEnd():*
            {
               TweenLite.killTweensOf(container);
               if(onEndMovie != null)
               {
                  onEndMovie.apply();
               }
            });
            TweenLite.to(container,5,tweenVar);
         });
         TweenLite.to(container,delayFrame,delayVar);
      }
      
      public static function setChoiceOutMovie(param1:Sprite) : void
      {
         var delayFrame:int;
         var delayVar:TweenLiteVars;
         var offsetY:Number = NaN;
         var container:Sprite = param1;
         if(container == null)
         {
            return;
         }
         TweenLite.killTweensOf(container);
         offsetY = 25;
         container.alpha = 1;
         container.cacheAsBitmap = true;
         delayFrame = 0;
         delayVar = new TweenLiteVars();
         delayVar.useFrames(true);
         delayVar.onComplete(function():*
         {
            var tweenVar:TweenLiteVars = new TweenLiteVars();
            tweenVar.useFrames(true);
            tweenVar.prop("alpha",0);
            tweenVar.prop("y",container.y + offsetY);
            tweenVar.onComplete(function onEnd():*
            {
               TweenLite.killTweensOf(container);
               DisplayUtil.stopAndRemove(container);
            });
            TweenLite.to(container,5,tweenVar);
         });
         TweenLite.to(container,delayFrame,delayVar);
      }
      
      public static function setMenuInMovie(param1:Sprite) : void
      {
         setChoiceInMovie(param1);
      }
      
      public static function setMenuOutMovie(param1:Sprite) : void
      {
         setChoiceOutMovie(param1);
      }
      
      public static function setContextInMovie(param1:TextField) : void
      {
         var delayFrame:int;
         var delayVar:TweenLiteVars;
         var text:TextField = param1;
         if(text == null)
         {
            return;
         }
         TweenLite.killTweensOf(text);
         text.blendMode = BlendMode.LAYER;
         text.alpha = 0;
         text.cacheAsBitmap = true;
         delayFrame = 5;
         delayVar = new TweenLiteVars();
         delayVar.useFrames(true);
         delayVar.onComplete(function():*
         {
            var tweenVar:TweenLiteVars = new TweenLiteVars();
            tweenVar.useFrames(true);
            tweenVar.prop("alpha",1);
            tweenVar.onComplete(function onEnd():*
            {
               TweenLite.killTweensOf(text);
            });
            TweenLite.to(text,20,tweenVar);
         });
         TweenLite.to(text,delayFrame,delayVar);
      }
      
      public static function setContextOutMovie(param1:TextField) : void
      {
         var delayFrame:int;
         var delayVar:TweenLiteVars;
         var text:TextField = param1;
         if(text == null)
         {
            return;
         }
         TweenLite.killTweensOf(text);
         text.blendMode = BlendMode.LAYER;
         text.alpha = 1;
         text.cacheAsBitmap = true;
         delayFrame = 0;
         delayVar = new TweenLiteVars();
         delayVar.useFrames(true);
         delayVar.onComplete(function():*
         {
            var tweenVar:TweenLiteVars = new TweenLiteVars();
            tweenVar.useFrames(true);
            tweenVar.prop("alpha",0);
            tweenVar.onComplete(function onEnd():*
            {
               TweenLite.killTweensOf(text);
            });
            TweenLite.to(text,5,tweenVar);
         });
         TweenLite.to(text,delayFrame,delayVar);
      }
      
      public static function setIconInMovie(param1:Sprite) : void
      {
         var delayFrame:int;
         var delayVar:TweenLiteVars;
         var offsetX:Number = NaN;
         var container:Sprite = param1;
         if(container == null)
         {
            return;
         }
         TweenLite.killTweensOf(container);
         offsetX = 250;
         container.x -= offsetX;
         container.visible = false;
         container.cacheAsBitmap = true;
         delayFrame = 10;
         delayVar = new TweenLiteVars();
         delayVar.useFrames(true);
         delayVar.onComplete(function():*
         {
            var tweenVar:TweenLiteVars = new TweenLiteVars();
            tweenVar.useFrames(true);
            tweenVar.prop("x",container.x + offsetX);
            tweenVar.onComplete(function onEnd():*
            {
               TweenLite.killTweensOf(container);
            });
            TweenLite.to(container,5,tweenVar);
            container.visible = true;
         });
         TweenLite.to(container,delayFrame,delayVar);
         container.visible = false;
      }
      
      public static function setIconOutMovie(param1:Sprite, param2:Function) : void
      {
         var delayFrame:int;
         var delayVar:TweenLiteVars;
         var offsetX:Number = NaN;
         var container:Sprite = param1;
         var onEnd:Function = param2;
         if(container == null)
         {
            return;
         }
         TweenLite.killTweensOf(container);
         offsetX = 250;
         container.cacheAsBitmap = true;
         delayFrame = 0;
         delayVar = new TweenLiteVars();
         delayVar.useFrames(true);
         delayVar.onComplete(function():*
         {
            var tweenVar:TweenLiteVars = new TweenLiteVars();
            tweenVar.ease(Quad.easeIn);
            tweenVar.useFrames(true);
            tweenVar.prop("x",container.x - offsetX);
            tweenVar.onComplete(function():*
            {
               TweenLite.killTweensOf(container);
               container.x += offsetX;
               if(onEnd != null)
               {
                  onEnd.apply();
               }
            });
            TweenLite.to(container,5,tweenVar);
         });
         TweenLite.to(container,delayFrame,delayVar);
      }
   }
}

