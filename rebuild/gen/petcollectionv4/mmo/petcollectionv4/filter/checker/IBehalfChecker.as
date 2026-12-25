// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import com.fairygui.GComponent;
   import mmo.petcollectionv4.logic.IPcv4Logic;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   
   public interface IBehalfChecker extends IPcv4Logic
   {
      
      function get name() : String;
      
      function isSelected() : Boolean;
      
      function get selectedIndex() : int;
      
      function setSelected(param1:Boolean) : void;
      
      function clickNext() : void;
      
      function acceptBehalf(param1:Pcv4Behalf) : Boolean;
      
      function loadIcon(param1:GComponent) : void;
      
      function get iconly() : Boolean;
      
      function isLogicOr() : Boolean;
   }
}

