// REVIVAL: the live client's small "loading" mark (mmo.common.Loading), whose pictures are later
// ones. Here show() shows nothing; the waiting movies are the 2014 one
// (mmo.common.viewloader.WaitingMovie of library_res/common_res_progress, loaded at the boot).
package mmo.common
{
   import flash.display.MovieClip;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.utils.getDefinitionByName;

   public class Loading extends Sprite
   {
      public function Loading()
      {
         super();
      }

      public static function show() : void
      {
      }

      public static function close() : void
      {
      }

      public static function reset() : void
      {
      }

      public static function prepareViewLoaderWaitingMovie(callback:Function) : void
      {
         if(callback != null)
         {
            callback();
         }
      }

      public static function createViewLoaderWaitingMovie() : Sprite
      {
         var s:Sprite = new Sprite();
         s.addChild(waitingMovie());
         return s;
      }

      /** The waiting movie as a bitmap movie clip (the live pet icons show it while they load). */
      public static function getBMCInstance() : BitmapMovieClip
      {
         return new BitmapMovieClip(waitingMovie());
      }

      private static function waitingMovie() : MovieClip
      {
         try
         {
            var c:Class = getDefinitionByName("mmo.common.viewloader.WaitingMovie") as Class;
            var mc:MovieClip = new c() as MovieClip;
            if(mc != null)
            {
               return mc;
            }
         }
         catch(e:Error)
         {
         }
         var blank:MovieClip = new MovieClip();
         var dot:Shape = new Shape();
         dot.graphics.beginFill(0, 0);
         dot.graphics.drawRect(0, 0, 1, 1);
         blank.addChild(dot);
         return blank;
      }
   }
}
