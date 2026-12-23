// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.scenetalk
{
   import mmo.interfaces.IInitService;
   import mmo.interfaces.IService;
   
   public interface ISceneTalkService extends IService, IInitService
   {
      
      function say(param1:String) : void;
      
      function smile(param1:int) : void;
      
      function getTalkMessageRec() : Array;
      
      function activate() : void;
      
      function deactivate() : void;
      
      function set isTalkable(param1:Boolean) : void;
      
      function get isTalkable() : Boolean;
      
      function set isSmilable(param1:Boolean) : void;
      
      function get isSmilable() : Boolean;
      
      function incErrCounter() : void;
      
      function get errCounter() : int;
   }
}

