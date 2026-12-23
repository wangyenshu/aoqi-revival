// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel
{
   import mmo.interfaces.formationpanel.attackorder.FormationAttackOrderInfo;
   import mmo.interfaces.formationpanel.fightpower.FormationFightPowerEftInfo;
   import mmo.interfaces.formationpanel.fightpower.FormationFightPowerInfo;
   import mmo.interfaces.formationpanel.formationbar.FormationBarInfo;
   import mmo.interfaces.formationpanel.formationbar.IFormationBarController;
   import mmo.interfaces.formationpanel.herobar.FormationHeroBarInfo;
   import mmo.interfaces.formationpanel.herobar.IFormationHeroBarController;
   import mmo.interfaces.formationpanel.herobar.IFormationHeroBarView;
   import mmo.interfaces.formationpanel.iconpanel.FormationIconPanelInfo;
   import mmo.interfaces.formationpanel.iconpanel.FormationPanelOperationEvent;
   import mmo.interfaces.formationpanel.iconpanel.IFormationIconPanelController;
   import mmo.interfaces.formationpanel.iconpanel.IFormationIconPanelView;
   import mmo.interfaces.formationpanel.iconpanel.OperationCommandData;
   import mmo.interfaces.formationpanel.iconpanel.SummonLightUpStrategyType;
   import mmo.interfaces.formationpanel.iconpanel.SummonUpdateStrategyType;
   import mmo.interfaces.formationpanel.psychics.FormationPsychicsBarInfo;
   import mmo.interfaces.formationpanel.psychics.IFormationPsychicsBarController;
   import mmo.interfaces.formationpanel.psychics.IFormationPsychicsBarView;
   import mmo.interfaces.formationpanel.transform.FormationTransformBarInfo;
   import mmo.interfaces.formationpanel.transform.IFormationTransformBarView;
   
   public class CompileFormationPanel
   {
      
      public function CompileFormationPanel()
      {
         super();
      }
      
      public static function compileMe() : void
      {
         var _loc1_:IFormationPanelModel = null;
         var _loc2_:IFormationPanelController = null;
         var _loc3_:FormationPanelModelEvent = null;
         var _loc4_:FormationBarInfo = null;
         var _loc5_:IFormationBarController = null;
         var _loc6_:FormationIconPanelInfo = null;
         var _loc7_:IFormationIconPanelController = null;
         var _loc8_:IFormationIconPanelView = null;
         var _loc9_:FormationHeroBarInfo = null;
         var _loc10_:IFormationHeroBarController = null;
         var _loc11_:IFormationHeroBarView = null;
         var _loc12_:FormationFightPowerInfo = null;
         var _loc13_:FormationFightPowerEftInfo = null;
         var _loc14_:FormationAttackOrderInfo = null;
         var _loc15_:FormationPanelView = null;
         var _loc16_:FormationPanelInfo = null;
         var _loc17_:OperationCommandData = null;
         var _loc18_:SummonUpdateStrategyType = null;
         var _loc19_:SummonLightUpStrategyType = null;
         var _loc20_:FormationPanelOperationEvent = null;
         var _loc21_:FormationPsychicsBarInfo = null;
         var _loc22_:IFormationPsychicsBarController = null;
         var _loc23_:IFormationPsychicsBarView = null;
         var _loc24_:IFormationTransformBarView = null;
         var _loc25_:FormationTransformBarInfo = null;
      }
   }
}

