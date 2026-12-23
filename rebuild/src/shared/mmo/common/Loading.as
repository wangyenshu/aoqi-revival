// REVIVAL: the live client's small "loading" mark (mmo.common.Loading), whose pictures are later
// ones. Here it shows nothing; createViewLoaderWaitingMovie gives an empty sprite.
package mmo.common
{
   import flash.display.Sprite;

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
         return new Sprite();
      }
   }
}
