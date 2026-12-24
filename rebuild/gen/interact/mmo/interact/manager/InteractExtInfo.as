// LATER: decompiled from the live interact/interactservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interact.manager
{
   public class InteractExtInfo
   {
      
      private var _file:String;
      
      private var _cls:String;
      
      private var _params:String;
      
      public function InteractExtInfo(param1:XML)
      {
         super();
         this._file = param1.@file;
         this._cls = param1.@cls;
         this._params = param1.@params;
      }
      
      public function get file() : String
      {
         return this._file;
      }
      
      public function get cls() : String
      {
         return this._cls;
      }
      
      public function get params() : String
      {
         return this._params;
      }
   }
}

