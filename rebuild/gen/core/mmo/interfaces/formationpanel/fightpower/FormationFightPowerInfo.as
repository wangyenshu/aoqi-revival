// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.fightpower
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.formationpanel.FormationPanelInfo;
   import mmo.interfaces.formationpanel.IFormationPanelModel;
   
   public class FormationFightPowerInfo extends FormationPanelInfo
   {
      
      public var cls:String = "mmo.formationpanel.FightPower_res";
      
      public var domain:ApplicationDomain = ApplicationDomain.currentDomain;
      
      public var initX:Number = 293.75;
      
      public var initY:Number = 383.65;
      
      public var isPlayUpdateEft:Boolean = true;
      
      public var eftResInfo:FormationFightPowerEftInfo = FormationFightPowerEftInfo.getDefault();
      
      public var enabledRiding:Boolean = false;
      
      public function FormationFightPowerInfo(param1:IFormationPanelModel)
      {
         super();
         this.domain = param1.domain;
      }
   }
}

