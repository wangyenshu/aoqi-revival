// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.formationpanelv3.extra
{
   public class FormationPanelExtraMultiForm
   {
      
      private var _groups:Array = [];
      
      public function FormationPanelExtraMultiForm()
      {
         super();
      }
      
      public static function create(param1:Array) : FormationPanelExtraMultiForm
      {
         var _loc3_:Array = null;
         var _loc2_:FormationPanelExtraMultiForm = new FormationPanelExtraMultiForm();
         for each(_loc3_ in param1)
         {
            _loc2_.addGroup(_loc3_);
         }
         return _loc2_;
      }
      
      public static function createEmpty() : FormationPanelExtraMultiForm
      {
         return new FormationPanelExtraMultiForm();
      }
      
      public function inExtra(param1:int) : Boolean
      {
         return this.findGroup(param1) != null;
      }
      
      public function getNext(param1:int) : int
      {
         return this.findGroup(param1).next(param1);
      }
      
      public function getGroupAheads() : Array
      {
         return this._groups.map(function(param1:MultiFormGroup, ... rest):int
         {
            return param1.ahead;
         });
      }
      
      public function sameGroup(param1:int, param2:int) : Boolean
      {
         return this.findGroup(param1) == this.findGroup(param2);
      }
      
      private function findGroup(param1:int) : MultiFormGroup
      {
         var petId:int = param1;
         return this._groups.filter(function(param1:MultiFormGroup, ... rest):Boolean
         {
            return param1.contains(petId);
         })[0];
      }
      
      public function addGroup(param1:Array) : void
      {
         this._groups.push(new MultiFormGroup(param1));
      }
   }
}

class MultiFormGroup
{
   
   private var _ids:Array;
   
   public function MultiFormGroup(param1:Array)
   {
      super();
      this._ids = param1.concat();
   }
   
   public function contains(param1:int) : Boolean
   {
      return this._ids.indexOf(param1) != -1;
   }
   
   public function next(param1:int) : int
   {
      var _loc2_:int = (this._ids.indexOf(param1) + 1) % this._ids.length;
      return this._ids[_loc2_];
   }
   
   public function get ahead() : int
   {
      return this._ids[0];
   }
}
