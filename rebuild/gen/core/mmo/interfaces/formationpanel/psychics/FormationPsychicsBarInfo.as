// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.psychics
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.formationpanel.FormationPanelInfo;
   import mmo.interfaces.formationpanel.IFormationPanelModel;
   
   public class FormationPsychicsBarInfo extends FormationPanelInfo
   {
      
      public var psychicsIconCls:String = "mmo.formationpanel.PsychicsSkillIcon_res";
      
      public var domain:ApplicationDomain = ApplicationDomain.currentDomain;
      
      public var psychicsIconX:Number = 340.65;
      
      public var psychicsIconY:Number = 119.15;
      
      public var multiPsychicsGuideCls:String = "mmo.formationpanel.MultiPsychicsGuide_res";
      
      public var multiPsychicsGuideX:Number = 497.95;
      
      public var multiPsychicsGuideY:Number = 542;
      
      public function FormationPsychicsBarInfo(param1:IFormationPanelModel)
      {
         super();
         this.domain = param1.domain;
      }
   }
}

