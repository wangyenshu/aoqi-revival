// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.helper
{
   import com.greensock.TweenLite;
   
   public class ActSimpleTweenMovie
   {
      
      public function ActSimpleTweenMovie(param1:Object, param2:Function = null, param3:Number = 0, param4:Number = 0, param5:Boolean = true, param6:Boolean = true)
      {
         var spMovie:Object = param1;
         var callBck:Function = param2;
         var startPx:Number = param3;
         var startPy:Number = param4;
         var lockScreen:Boolean = param5;
         var autoHide:Boolean = param6;
         super();
         if(spMovie == null)
         {
            return;
         }
         if(lockScreen)
         {
            ActUtil.taskHelper.lockScreen(true);
         }
         TweenLite.killTweensOf(spMovie);
         spMovie.x = startPx;
         spMovie.y = startPy;
         spMovie.visible = true;
         spMovie.alpha = 1;
         TweenLite.to(spMovie,1,{
            "y":spMovie.y - 20,
            "onComplete":function():*
            {
               TweenLite.to(spMovie,1,{
                  "y":spMovie.y - 20,
                  "alpha":0.1,
                  "onComplete":function():*
                  {
                     spMovie.x = startPx;
                     spMovie.y = startPy;
                     if(autoHide)
                     {
                        spMovie.visible = false;
                     }
                     if(lockScreen)
                     {
                        ActUtil.taskHelper.lockScreen(false);
                     }
                     ActUtil.applyCallback(callBck);
                  }
               });
            }
         });
      }
   }
}

