// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material.panel.strategy
{
   import mmo.material.panel.MaterialPanelData;
   
   public class NoViewStrategy implements IGetViewStrategy
   {
      
      public function NoViewStrategy()
      {
         super();
      }
      
      public function getView(param1:MaterialPanelData, param2:Function) : void
      {
         param2();
      }
   }
}

