// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.shareobject
{
   import flash.net.SharedObject;
   
   internal class LocalDataBySharedObject implements LocalData
   {
      
      private var _so:SharedObject;
      
      public function LocalDataBySharedObject(param1:SharedObject)
      {
         super();
         this._so = param1;
      }
      
      public function getValue(param1:String) : Object
      {
         return this._so.data[param1];
      }
      
      public function setValue(param1:String, param2:Object) : void
      {
         this._so.data[param1] = param2;
      }
      
      public function flush() : void
      {
         try
         {
            this._so.flush();
         }
         catch(e:Error)
         {
         }
      }
   }
}

