// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.command
{
   import flash.events.IEventDispatcher;
   
   public interface ISceneCommand extends IEventDispatcher
   {
      
      function execute(param1:Object) : void;
      
      function cancel() : void;
   }
}

