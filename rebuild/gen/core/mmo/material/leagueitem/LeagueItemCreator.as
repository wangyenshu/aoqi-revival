// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.leagueitem
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class LeagueItemCreator extends ViewCreatorBase
   {
      
      public function LeagueItemCreator()
      {
         super(MaterialTypes.LEAGUE_ITEM);
         this.viewPrefix = "mmo.leagueitem.view";
         this.viewUrl = "leagueitem/view";
      }
   }
}

