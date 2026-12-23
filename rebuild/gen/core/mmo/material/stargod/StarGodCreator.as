// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.stargod
{
   import mmo.interfaces.material.MaterialTypes;
   import mmo.material.ViewCreatorBase;
   
   public class StarGodCreator extends ViewCreatorBase
   {
      
      public function StarGodCreator()
      {
         super(MaterialTypes.TYPE_FAMILY);
         this.viewPrefix = "mmo.stargodres.StarGod";
         this.viewUrl = "stargodres/stargod";
      }
   }
}

