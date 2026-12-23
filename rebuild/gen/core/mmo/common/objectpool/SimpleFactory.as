// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.objectpool
{
   internal class SimpleFactory implements IObjectPoolFactory
   {
      
      private var _class:Class;
      
      public function SimpleFactory(param1:Class)
      {
         super();
         this._class = param1;
      }
      
      public function create() : *
      {
         return new this._class();
      }
   }
}

