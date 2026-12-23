// REVIVAL: the live client's "please wait" layer (mmo.common.ProgressFullSprite), whose pictures
// are later ones. Here it does nothing: the 2014 loader shows its own loading pictures.
package mmo.common
{
   import flash.display.Sprite;

   public class ProgressFullSprite extends Sprite
   {
      public function ProgressFullSprite()
      {
         super();
      }

      public static function show(modal:Boolean = false, text:String = "") : void
      {
      }

      public static function showFullScreenLoading(text:String = "请稍等……", tips:String = "") : void
      {
      }

      public static function close(key:String = "") : void
      {
      }

      public static function reset() : void
      {
      }
   }
}
