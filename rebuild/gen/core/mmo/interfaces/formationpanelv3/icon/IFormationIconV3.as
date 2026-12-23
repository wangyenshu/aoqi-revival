// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv3.icon
{
   import com.fairygui.GComponent;
   
   public interface IFormationIconV3
   {
      
      function addExtChild(param1:GComponent, param2:Boolean = true) : void;
      
      function removeExtChild(param1:GComponent) : void;
      
      function getExtChild(param1:String) : GComponent;
      
      function setChildVisible(param1:String, param2:Boolean) : void;
      
      function get index() : int;
   }
}

