// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.view.section
{
   import com.fairygui.GComponent;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.petcollectionv4.controller.Pcv4Controller;
   import mmo.petcollectionv4.model.IPcv4Model;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   
   public class Pcv4DetailPage extends Pcv4ResWrap
   {
      
      private var _inited:Boolean = false;
      
      private var _behalf:Pcv4Behalf;
      
      protected var _model:IPcv4Model = Pcv4Controller.instance().getModel();
      
      public function Pcv4DetailPage(param1:GComponent)
      {
         super(param1);
         this.initComponents();
      }
      
      public function hasInited() : Boolean
      {
         return this._inited;
      }
      
      public function get behalf() : Pcv4Behalf
      {
         return this._behalf;
      }
      
      override protected function initComponents() : void
      {
         super.initComponents();
      }
      
      public function changeBehalf(param1:Pcv4Behalf) : void
      {
         this.doChange(param1);
         this._inited = true;
         this.updatePage();
      }
      
      protected function doChange(param1:Pcv4Behalf) : void
      {
         this._behalf = param1;
      }
      
      protected function get pddi() : PetDictionaryDataItem
      {
         return this._behalf.dicData;
      }
      
      protected function updatePage() : void
      {
      }
      
      override public function dispose() : void
      {
         this._model = null;
         this._behalf = null;
         super.dispose();
      }
   }
}

