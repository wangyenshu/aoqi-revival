// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.herobar
{
   import flash.system.ApplicationDomain;
   import mmo.interfaces.formationpanel.FormationPanelInfo;
   import mmo.interfaces.formationpanel.IFormationPanelModel;
   
   public class FormationHeroBarInfo extends FormationPanelInfo
   {
      
      public var heroBarIconCls:String = "mmo.formationpanel.HeroBarIcon_res";
      
      public var domain:ApplicationDomain = ApplicationDomain.currentDomain;
      
      public var DeltaImgHeroBarIconX:int = -68;
      
      public var DeltaImgHeroBarIconY:int = -208;
      
      public var heroBarIconX:Number = 345.85;
      
      public var heroBarIconY:Number = 171.25;
      
      public var heroBarCls:String = "mmo.formationpanel.HeroBar_res";
      
      public var heroBarX:Number = 247.95;
      
      public var heroBarY:Number = 454.9;
      
      public var heroNameBarCls:String = "mmo.formationpanel.HeroSkillNameBar_res";
      
      public var enabledRiding:Boolean = false;
      
      public function FormationHeroBarInfo(param1:IFormationPanelModel)
      {
         super();
         this.domain = param1.domain;
      }
      
      public function setHeroBarIconCoordinate(param1:int, param2:int, param3:int, param4:int) : void
      {
         this.heroBarX = param1;
         this.heroBarY = param2;
         this.heroBarIconX = param3 + this.DeltaImgHeroBarIconX;
         this.heroBarIconY = param4 + this.DeltaImgHeroBarIconY;
      }
   }
}

