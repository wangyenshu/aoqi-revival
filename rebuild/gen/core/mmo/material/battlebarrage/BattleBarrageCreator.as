// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.battlebarrage
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   internal class BattleBarrageCreator extends ViewCreatorBase
   {
      
      public function BattleBarrageCreator()
      {
         super(MaterialTypes.BATTLE_BARRAGE);
         this.viewPrefix = "mmo.battlebarrage.view";
         this.viewUrl = "battlebarrage/view/view";
      }
   }
}

