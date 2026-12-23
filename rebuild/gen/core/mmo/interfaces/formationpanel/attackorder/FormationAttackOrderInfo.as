// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.attackorder
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.formationpanel.FormationPanelInfo;
   import mmo.interfaces.formationpanel.IFormationPanelModel;
   
   public class FormationAttackOrderInfo extends FormationPanelInfo
   {
      
      public var cls:String = "mmo.formationpanel.AttackOrder_res";
      
      public var domain:ApplicationDomain = ApplicationDomain.currentDomain;
      
      public var initX:Number = 314;
      
      public var initY:Number = 177.85;
      
      public function FormationAttackOrderInfo(param1:IFormationPanelModel)
      {
         super();
         this.domain = param1.domain;
      }
   }
}

