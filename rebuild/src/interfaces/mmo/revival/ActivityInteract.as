// REVIVAL: the scene scripts of 2014 that extend NewActivityBase (interactext/kingsword, wuyuetian,
// twopetback …, listed in the 2014 iconfig) were IInteract through their base: the 2014 base's init
// started the activity and told that it had, its dispose ended it. The live base is no IInteract,
// and the later copies of some scripts (interactext/landgift, activity20140613/aoqisafe) declare an
// init of their own on it, which a base with an init would make an illegal override (Error #1053).
// So the base stays as it is and the scene script service hands such a script to it through this
// stand-in (wrap). A script of the login's list (<f>) is not opened at once (revivalFirstExt):
// their later copies open their panels when started (the purchase promotions of 2016 would all pop
// up at every login).
package mmo.revival
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.interact.IInteract;
   import mmo.interfaces.interact.InteractEvent;
   import mmo.interfaces.newactivity.NewActivityBase;

   public class ActivityInteract extends EventDispatcher implements IInteract
   {
      /** Set by the scene script service for a script of the login's list: it is not opened at once. */
      public var revivalFirstExt:Boolean = false;

      private var _act:NewActivityBase;

      public function ActivityInteract(act:NewActivityBase)
      {
         super();
         this._act = act;
      }

      /** The script as an IInteract: itself when it is one, else its stand-in when it is an activity. */
      public static function wrap(script:*) : IInteract
      {
         if(script is IInteract)
         {
            return script as IInteract;
         }
         if(script is NewActivityBase)
         {
            return new ActivityInteract(script as NewActivityBase);
         }
         return null;
      }

      public function get activity() : NewActivityBase
      {
         return this._act;
      }

      public function init() : void
      {
         if(!this.revivalFirstExt)
         {
            this._act.initActivity();
         }
         this.dispatchEvent(new InteractEvent(InteractEvent.INITED, null));
      }

      public function dispose() : void
      {
         this._act.disposeActivity();
      }
   }
}
