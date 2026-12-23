// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.events.Event;
   
   public class MaterialUseEvent extends Event
   {
      
      public static const MATERIAL_USE:String = "materialuse";
      
      private var _params:Object;
      
      public function MaterialUseEvent(param1:String, param2:Object)
      {
         super(param1);
         this._params = param2;
      }
      
      public function get desc() : String
      {
         return ResultConst.getResultConstById(this._params.r).desc;
      }
      
      public function get result() : int
      {
         return this._params.r;
      }
      
      public function isSucceed() : Boolean
      {
         return this.result == ResultConst.SUCCESS.resultId;
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

