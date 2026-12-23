// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.formationbar
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.formationpanel.FormationPanelInfo;
   import mmo.interfaces.formationpanel.IFormationPanelModel;
   
   public class FormationBarInfo extends FormationPanelInfo
   {
      
      public var barCls:String = "mmo.formationpanel.FormationBar_res";
      
      public var tipsCls:String = "mmo.formationpanel.FormationBarTips_res";
      
      public var domain:ApplicationDomain = ApplicationDomain.currentDomain;
      
      public var initX:Number = 144.3;
      
      public var initY:Number = 133.1;
      
      public var intervalY:Number = 38;
      
      public function FormationBarInfo(param1:IFormationPanelModel)
      {
         super();
         this.domain = param1.domain;
      }
   }
}

