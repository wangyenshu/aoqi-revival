// LATER: decompiled from the live petcollectionv4/petcollection.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.petcollectionv4.filter.group
{
   import mmo.petcollectionv4.filter.checker.IBehalfChecker;
   import mmo.petcollectionv4.logic.Pcv4Logics;
   
   public class Pcv4BehalfFilterAnyGroup extends Pcv4Logics implements IPcv4PetFilterGroup
   {
      
      private var _name:String;
      
      public function Pcv4BehalfFilterAnyGroup(param1:String)
      {
         super(false,[]);
         this._name = param1;
         this.initCheckers();
      }
      
      public function get name() : String
      {
         return this._name;
      }
      
      public function getCheckers() : Array
      {
         return logics;
      }
      
      public function isAnySelected() : Boolean
      {
         return logics.some(function(param1:IBehalfChecker, ... rest):Boolean
         {
            return param1.isSelected();
         });
      }
      
      protected function initCheckers() : void
      {
      }
      
      override public function using() : Boolean
      {
         return this.isAnySelected();
      }
      
      override public function output(param1:*) : Boolean
      {
         if(!this.isAnySelected())
         {
            return true;
         }
         return super.output(param1);
      }
      
      public function clearAll() : void
      {
         logics.forEach(function(param1:IBehalfChecker, ... rest):void
         {
            param1.setSelected(false);
         });
      }
   }
}

