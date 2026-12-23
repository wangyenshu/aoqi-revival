// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   public class GlobalVariable
   {
      
      private static var _instance:GlobalVariable;
      
      private var obj:Object = {};
      
      public function GlobalVariable()
      {
         super();
      }
      
      public static function get instance() : GlobalVariable
      {
         if(_instance == null)
         {
            _instance = new GlobalVariable();
         }
         return _instance;
      }
      
      public function Variable() : *
      {
      }
      
      public function setVar(param1:String, param2:Object) : void
      {
         this.obj[param1] = param2;
      }
      
      public function getVar(param1:*) : Object
      {
         return this.obj[param1];
      }
      
      public function remove(param1:*) : void
      {
         delete this.obj[param1];
      }
   }
}

