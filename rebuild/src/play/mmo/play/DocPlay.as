// REBUILT: document class of play.swf (play.swf?140929 is lost). The login loads it after the
// login and calls init(); it starts the boot of the game (BootLoader). The scene engine's classes
// (mmo.play.*) are in library/interfaces.swf (rebuild/gen/core, from the live play.swf).
package mmo.play
{
   import flash.display.Sprite;

   public class DocPlay extends Sprite
   {
      private var boot:BootLoader;

      public function DocPlay()
      {
         super();
      }

      public function init() : *
      {
         this.boot = new BootLoader();
         this.boot.start();
      }
   }
}
