// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.material
{
   import flash.events.Event;
   
   public class AmountUpdateEvent extends Event
   {
      
      public static const ON_USERMATERIAL_CHANGED:String = "onUserMaterialChanged";
      
      public static const AMOUNT_UPDATE:String = "amount_update";
      
      private var _param:Object;
      
      public function AmountUpdateEvent(param1:String, param2:Object = null)
      {
         super(param1);
         this._param = param2;
      }
      
      public function get param() : Object
      {
         return this._param;
      }
   }
}

