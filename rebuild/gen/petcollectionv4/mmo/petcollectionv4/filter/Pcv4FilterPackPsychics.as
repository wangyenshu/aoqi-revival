// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter
{
   import mmo.petcollectionv4.filter.checker.PsychicsChecker;
   import mmo.petcollectionv4.filter.group.Pcv4BehalfFilterAnyGroup;
   import mmo.petcollectionv4.other.Pcv4Psychics;
   
   public class Pcv4FilterPackPsychics extends Pcv4FilterPack
   {
      
      public function Pcv4FilterPackPsychics()
      {
         super(false);
         this.initLogic();
      }
      
      private function initLogic() : void
      {
         var _groups:Array = null;
         var _eras:Array = null;
         _groups = [];
         _eras = [];
         Pcv4Psychics.values().forEach(function(param1:Pcv4Psychics, ... rest):void
         {
            var _loc4_:Pcv4BehalfFilterAnyGroup = null;
            var _loc5_:Pcv4BehalfFilterAnyGroup = null;
            var _loc3_:int = _eras.indexOf(param1.era);
            if(_loc3_ != -1)
            {
               _loc4_ = _groups[_loc3_];
               _loc4_.pushLogic(new PsychicsChecker(param1));
            }
            else
            {
               _loc5_ = new Pcv4BehalfFilterAnyGroup(param1.era);
               _loc5_.pushLogic(new PsychicsChecker(param1));
               _groups.push(_loc5_);
               _eras.push(param1.era);
            }
         });
         _groups.forEach(function(param1:Pcv4BehalfFilterAnyGroup, ... rest):void
         {
            pushLogic(param1);
         });
      }
   }
}

