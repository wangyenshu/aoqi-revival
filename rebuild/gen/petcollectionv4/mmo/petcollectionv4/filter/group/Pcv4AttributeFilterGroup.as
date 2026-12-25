// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.group
{
   import mmo.petcollectionv4.filter.checker.AttributeChecker;
   
   public class Pcv4AttributeFilterGroup extends Pcv4BehalfFilterAnyGroup
   {
      
      public function Pcv4AttributeFilterGroup(param1:Object)
      {
         var stableObject:Object = param1;
         super(stableObject["title"]);
         stableObject["contains"].forEach(function(param1:int, param2:int, ... rest):void
         {
            pushLogic(new AttributeChecker(param1));
         });
      }
   }
}

