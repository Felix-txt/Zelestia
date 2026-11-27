export type ValidationRule = (value: string | undefined | null) => boolean | string

export const nameRules: ValidationRule[] = [
    (name) => {
      if(name) return true;
      return "Required"
    }
]

export const passwordRule: ValidationRule[] = [
    (name) => {
        if(name) return true;
        return "Required"
    }
]