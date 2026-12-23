// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanel.iconpanel
{
   import mmo.interfaces.formationpanel.IFormationPanelModel;
   import mmo.interfaces.formationpanel.psychics.FormationPsychicsBarInfo;
   import mmo.interfaces.formationpanel.transform.FormationTransformBarInfo;
   
   public class FormationAllEffectIconConf
   {
      
      public var psychicsBarInfo:FormationPsychicsBarInfo;
      
      public var transformBarInfo:FormationTransformBarInfo;
      
      private var _usingSummonedMorePanelExt:Boolean = false;
      
      private var _showTransformBar:Boolean = false;
      
      public var barCls:String = "mmo.formationpanel.AllEffectIcon_res";
      
      public var barX:Number = 340.65;
      
      public var barY:Number = 119.15;
      
      public function FormationAllEffectIconConf(param1:IFormationPanelModel)
      {
         super();
         this.transformBarInfo = new FormationTransformBarInfo();
         this.psychicsBarInfo = new FormationPsychicsBarInfo(param1);
      }
      
      public function get showTransformBar() : Boolean
      {
         return this._showTransformBar;
      }
      
      public function set showTransformBar(param1:Boolean) : void
      {
         this._showTransformBar = param1;
      }
      
      public function set usingSummonedMorePanelExt(param1:Boolean) : void
      {
         this._usingSummonedMorePanelExt = param1;
      }
      
      public function get usingSummonedMorePanelExt() : Boolean
      {
         return this._usingSummonedMorePanelExt;
      }
   }
}

