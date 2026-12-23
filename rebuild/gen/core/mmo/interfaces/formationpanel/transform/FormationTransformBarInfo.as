// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.transform
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.formationpanel.FormationPanelInfo;
   
   public class FormationTransformBarInfo extends FormationPanelInfo
   {
      
      public var transformTargetSelectResUrl:* = "formationpanel/formationpanel_res";
      
      public var transformTargetSelectResCls:* = "mmo.formationpanel.TransformSkilSelectPanel";
      
      public var transformBarCls:String = "mmo.formationpanel.TransformSkillBar_res";
      
      public var domain:ApplicationDomain = ApplicationDomain.currentDomain;
      
      public var checkRentPet:Boolean = false;
      
      public var needPlayTransformSkillTeachMov:Boolean = false;
      
      public var transformBarX:Number = 340.65;
      
      public var transformBarY:Number = 119.15;
      
      public function FormationTransformBarInfo()
      {
         super();
      }
   }
}

