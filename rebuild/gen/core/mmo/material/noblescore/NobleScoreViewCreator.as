// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.noblescore
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class NobleScoreViewCreator extends ViewCreatorBase
   {
      
      public function NobleScoreViewCreator()
      {
         super(MaterialTypes.NOBLE_SCORE);
         this.viewPrefix = "mmo.noblescore.view";
         this.viewUrl = "noblescore/view";
      }
   }
}

