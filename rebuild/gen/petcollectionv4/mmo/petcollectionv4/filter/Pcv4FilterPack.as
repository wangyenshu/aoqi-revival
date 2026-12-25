// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter
{
   import mmo.petcollectionv4.filter.group.IPcv4PetFilterGroup;
   import mmo.petcollectionv4.logic.Pcv4Logics;
   
   public class Pcv4FilterPack extends Pcv4Logics
   {
      
      public function Pcv4FilterPack(param1:Boolean = true)
      {
         super(param1,[]);
      }
      
      public function addGroups(param1:Array, param2:Class) : Pcv4FilterPack
      {
         var stableArr:Array = param1;
         var cls:Class = param2;
         stableArr.forEach(function(param1:Object, ... rest):void
         {
            pushLogic(new cls(param1));
         });
         return this;
      }
      
      public function countItems() : int
      {
         var c:int = 0;
         c = 0;
         logics.forEach(function(param1:IPcv4PetFilterGroup, ... rest):void
         {
            c += param1.getCheckers().length;
         });
         return c;
      }
   }
}

