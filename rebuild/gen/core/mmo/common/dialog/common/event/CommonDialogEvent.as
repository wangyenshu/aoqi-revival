// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog.common.event
{
   import flash.events.Event;
   
   public class CommonDialogEvent extends Event
   {
      
      public static const SHOW:String = "show";
      
      public static const CLOSE:String = "close";
      
      private var _params:Object;
      
      public function CommonDialogEvent(param1:String, param2:Object = null)
      {
         this._params = param2;
         super(param1);
      }
      
      public function get params() : Object
      {
         return this._params;
      }
   }
}

