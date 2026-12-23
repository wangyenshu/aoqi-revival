// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.goldenteamscore
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class GoldenTeamScoreCreator extends ViewCreatorBase
   {
      
      public function GoldenTeamScoreCreator()
      {
         super(MaterialTypes.GOLDEN_FIGHT_TEAM_SCORE);
         this.viewPrefix = "mmo.goldenteamscore.view";
         this.viewUrl = "goldenfightteamscore/view";
      }
   }
}

