// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlecardface
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   internal class BattleCardFaceCreator extends ViewCreatorBase
   {
      
      public function BattleCardFaceCreator(param1:Boolean = false)
      {
         super(MaterialTypes.BATTLE_CARD_FACE);
         this.viewPrefix = param1 ? "mmo.battlecardface.CardFaceTiny_" : "mmo.battlecardface.view";
         this.viewUrl = param1 ? "battlecardface/tiny/cardfacetiny_" : "battlecardface/view/view";
      }
   }
}

