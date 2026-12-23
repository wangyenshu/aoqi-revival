// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.sequencehandle
{
   import mmo.interfaces.IInitService;
   
   public interface ISequenceHandleService extends IInitService
   {
      
      function validateDone(param1:String) : Boolean;
      
      function submitPopupPanel(param1:*, param2:Object) : void;
   }
}

