// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.group
{
   import mmo.petcollectionv4.filter.checker.QualityChecker;
   
   public class Pcv4QualityFilterGroup extends Pcv4BehalfFilterAnyGroup
   {
      
      public function Pcv4QualityFilterGroup(param1:Object)
      {
         var stableObject:Object = param1;
         super(stableObject["title"]);
         stableObject["contains"].map(function(param1:String, param2:int, param3:Array):void
         {
            pushLogic(new QualityChecker(param1));
         });
      }
   }
}

