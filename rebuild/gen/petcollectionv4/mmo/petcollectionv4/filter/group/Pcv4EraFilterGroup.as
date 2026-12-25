// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.group
{
   import mmo.petcollectionv4.filter.checker.EraChecker;
   
   public class Pcv4EraFilterGroup extends Pcv4BehalfFilterAnyGroup
   {
      
      public function Pcv4EraFilterGroup(param1:Object)
      {
         var stableObject:Object = param1;
         super(stableObject["title"]);
         stableObject["contains"].map(function(param1:String, param2:int, param3:Array):void
         {
            pushLogic(new EraChecker(param1,param2 == 0 ? "" : param3[param2 - 1]));
         });
      }
   }
}

