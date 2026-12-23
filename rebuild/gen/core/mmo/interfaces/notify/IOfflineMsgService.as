// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.notify
{
   import mmo.interfaces.IService;
   
   public interface IOfflineMsgService extends IService
   {
      
      function initOfflineMsgs() : void;
      
      function getMsgConntainer() : Vector.<OfflineMessage>;
   }
}

