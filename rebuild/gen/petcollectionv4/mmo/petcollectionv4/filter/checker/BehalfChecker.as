// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import com.fairygui.GComponent;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.petcollectionv4.model.Pcv4Behalf;
   
   public class BehalfChecker implements IBehalfChecker
   {
      
      private var _selected:Boolean;
      
      public function BehalfChecker(param1:Boolean = false)
      {
         super();
         this._selected = param1;
      }
      
      public function get name() : String
      {
         return "";
      }
      
      public function isSelected() : Boolean
      {
         return this._selected;
      }
      
      public function get selectedIndex() : int
      {
         return this.isSelected() ? 1 : 0;
      }
      
      public function setSelected(param1:Boolean) : void
      {
         this._selected = param1;
      }
      
      public function clickNext() : void
      {
         this._selected = !this._selected;
      }
      
      public function isLogicOr() : Boolean
      {
         return true;
      }
      
      public function using() : Boolean
      {
         return this.isSelected();
      }
      
      public function output(param1:*) : Boolean
      {
         if(param1 is Pcv4Behalf)
         {
            return this.acceptBehalf(param1);
         }
         if(param1 is PetDictionaryDataItem)
         {
            return this.accept(param1);
         }
         return false;
      }
      
      public function acceptBehalf(param1:Pcv4Behalf) : Boolean
      {
         return this.accept(param1.dicData);
      }
      
      protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         return false;
      }
      
      public function loadIcon(param1:GComponent) : void
      {
      }
      
      public function get iconly() : Boolean
      {
         return false;
      }
   }
}

