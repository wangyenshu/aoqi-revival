// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv2.icon
{
   import flash.display.Sprite;
   
   public interface IFormationIcon
   {
      
      function addExtChild(param1:Sprite) : void;
      
      function removeExtChild(param1:Sprite) : void;
      
      function getExtChild(param1:String) : Sprite;
      
      function setChildVisible(param1:String, param2:Boolean) : void;
      
      function get index() : int;
   }
}

