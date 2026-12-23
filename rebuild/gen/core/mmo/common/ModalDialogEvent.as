// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common
{
   import flash.events.Event;
   
   public class ModalDialogEvent extends Event
   {
      
      public static const OK:String = "ModalDialogOK";
      
      public static const CANCEL:String = "ModalDialogCancel";
      
      public static const CLOSE:String = "ModalDialogClose";
      
      public function ModalDialogEvent(param1:String)
      {
         super(param1);
      }
   }
}

