// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battleloadingstyle
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   internal class BattleLoadingStyleCreator extends ViewCreatorBase
   {
      
      public function BattleLoadingStyleCreator(param1:Boolean = false)
      {
         super(MaterialTypes.BATTLE_LOADING_STYLE);
         this.viewPrefix = param1 ? "mmo.battleloadingstyle.LoadingStyleTiny_" : "mmo.battleloadingstyle.view";
         this.viewUrl = param1 ? "battleloadingstyle/tiny/styletiny_" : "battleloadingstyle/view/view";
      }
   }
}

