// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formation
{
   import flash.display.MovieClip;
   import flash.display.Sprite;
   
   public interface IFormationImageIcon
   {
      
      function addExtChild(param1:Sprite) : void;
      
      function removeExtChild(param1:Sprite) : void;
      
      function getExtChild(param1:String) : Sprite;
      
      function set mouseEnabled(param1:Boolean) : void;
      
      function get inputPetInfo() : *;
      
      function get res() : MovieClip;
   }
}

