// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.group
{
   import mmo.petcollectionv4.logic.IPcv4Logic;
   
   public interface IPcv4PetFilterGroup extends IPcv4Logic
   {
      
      function get name() : String;
      
      function getCheckers() : Array;
      
      function isAnySelected() : Boolean;
      
      function clearAll() : void;
   }
}

