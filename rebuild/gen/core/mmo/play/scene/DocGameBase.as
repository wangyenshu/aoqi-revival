// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene
{
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   
   public class DocGameBase extends MovieClip
   {
      
      public function DocGameBase()
      {
         super();
      }
      
      public function get game() : DisplayObject
      {
         throw new Error("DocGameBase::get game()是虚方法!!");
      }
   }
}

