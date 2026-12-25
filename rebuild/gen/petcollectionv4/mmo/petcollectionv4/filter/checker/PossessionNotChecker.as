// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import mmo.petcollectionv4.controller.Pcv4Controller;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   
   public class PossessionNotChecker extends BehalfChecker
   {
      
      public function PossessionNotChecker()
      {
         super(true);
      }
      
      override public function get name() : String
      {
         return "未拥有";
      }
      
      override public function acceptBehalf(param1:Pcv4Behalf) : Boolean
      {
         return isSelected() || Pcv4Controller.instance().getModel().hasGotPet(param1.raceId);
      }
   }
}

