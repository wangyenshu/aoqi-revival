// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.group
{
   import mmo.petcollectionv4.filter.checker.EntryChecker;
   
   public class Pcv4EntryFilterGroup extends Pcv4BehalfFilterAnyGroup
   {
      
      public function Pcv4EntryFilterGroup(param1:Object)
      {
         var stableObject:Object = param1;
         super(stableObject["title"]);
         stableObject["contains"].forEach(function(param1:String, ... rest):void
         {
            pushLogic(new EntryChecker(param1));
         });
      }
   }
}

