// REVIVAL: a small stand-in for the Ash framework's signals (ash.signals), which later modules name
// (formationpanel/formationpanelservice, a later copy: its icon panels keep an update signal) and
// which no 2014 library holds. Written for this project; listeners are called in the order added.
package ash.signals
{
   public class SignalBase
   {
      protected var listeners:Array = [];

      protected var once:Array = [];

      public function SignalBase()
      {
         super();
      }

      public function add(listener:Function) : void
      {
         if(listener != null && this.listeners.indexOf(listener) < 0)
         {
            this.listeners.push(listener);
         }
      }

      public function addOnce(listener:Function) : void
      {
         this.add(listener);
         if(this.once.indexOf(listener) < 0)
         {
            this.once.push(listener);
         }
      }

      public function remove(listener:Function) : void
      {
         var i:int = this.listeners.indexOf(listener);
         if(i >= 0)
         {
            this.listeners.splice(i,1);
         }
         i = this.once.indexOf(listener);
         if(i >= 0)
         {
            this.once.splice(i,1);
         }
      }

      public function removeAll() : void
      {
         this.listeners = [];
         this.once = [];
      }

      public function get numListeners() : uint
      {
         return this.listeners.length;
      }

      protected function call(args:Array) : void
      {
         var each:Function = null;
         for each(each in this.listeners.concat())
         {
            if(this.once.indexOf(each) >= 0)
            {
               this.remove(each);
            }
            each.apply(null,args);
         }
      }
   }
}
