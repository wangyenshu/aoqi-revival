// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.checker
{
   import com.fairygui.GComponent;
   import mmo.interfaces.pet.data.PetAttr;
   import mmo.interfaces.pet.data.PetDictionaryDataItem;
   import mmo.petcollectionv4.other.Pcv4Util;
   
   public class AttributeChecker extends BehalfChecker
   {
      
      private var _id:int;
      
      public function AttributeChecker(param1:int)
      {
         super();
         this._id = param1;
      }
      
      override public function get name() : String
      {
         return PetAttr.valueOfId(this.attribute).name;
      }
      
      public function get attribute() : int
      {
         return this._id;
      }
      
      override protected function accept(param1:PetDictionaryDataItem) : Boolean
      {
         return param1.hasAttribute(this._id);
      }
      
      override public function loadIcon(param1:GComponent) : void
      {
         Pcv4Util.setAttributeIcon(param1,this._id);
      }
      
      override public function get iconly() : Boolean
      {
         return true;
      }
   }
}

